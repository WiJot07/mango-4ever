"""Write a minimal MPQ archive (format version 1) that WoW 1.12 can load.

Files are stored uncompressed, which the client accepts. Enough to ship a
client patch such as patch-3.MPQ with a few replaced DBC files. A reader for
such archives is included so a build can check its own output. Standard
library only.
"""

import struct

_FILE_EXISTS = 0x80000000
_FILE_COMPRESSED = 0x0000FF00
_HASH_EMPTY = 0xFFFFFFFF


def _crypt_table():
    table = [0] * 0x500
    seed = 0x00100001
    for i in range(0x100):
        for j in range(5):
            seed = (seed * 125 + 3) % 0x2AAAAB
            high = (seed & 0xFFFF) << 16
            seed = (seed * 125 + 3) % 0x2AAAAB
            table[i + j * 0x100] = high | (seed & 0xFFFF)
    return table


_TABLE = _crypt_table()


def hash_string(text, hash_type):
    seed1, seed2 = 0x7FED7FED, 0xEEEEEEEE
    for ch in text.upper().encode("ascii"):
        value = _TABLE[(hash_type << 8) + ch]
        seed1 = (value ^ (seed1 + seed2)) & 0xFFFFFFFF
        seed2 = (ch + seed1 + seed2 + (seed2 << 5) + 3) & 0xFFFFFFFF
    return seed1


def _encrypt(words, key):
    seed = 0xEEEEEEEE
    out = []
    for word in words:
        seed = (seed + _TABLE[0x400 + (key & 0xFF)]) & 0xFFFFFFFF
        out.append((word ^ (key + seed)) & 0xFFFFFFFF)
        key = ((~key << 0x15) + 0x11111111 | key >> 0x0B) & 0xFFFFFFFF
        seed = (word + seed + (seed << 5) + 3) & 0xFFFFFFFF
    return out


def _decrypt(words, key):
    seed = 0xEEEEEEEE
    out = []
    for word in words:
        seed = (seed + _TABLE[0x400 + (key & 0xFF)]) & 0xFFFFFFFF
        plain = (word ^ (key + seed)) & 0xFFFFFFFF
        out.append(plain)
        key = ((~key << 0x15) + 0x11111111 | key >> 0x0B) & 0xFFFFFFFF
        seed = (plain + seed + (seed << 5) + 3) & 0xFFFFFFFF
    return out


def write_mpq(path, files):
    """Write files, a dict of archive name to bytes, to an MPQ at path.

    Archive names use backslashes, for example DBFilesClient\\Talent.dbc.
    A (listfile) is added so tools can list the contents.
    """
    files = dict(files)
    files["(listfile)"] = "\r\n".join(sorted(files)).encode("ascii") + b"\r\n"
    names = sorted(files)

    hash_size = 16
    while hash_size < len(names) * 2:
        hash_size *= 2

    header_size = 32
    data = bytearray()
    blocks = []
    for name in names:
        content = files[name]
        blocks.append((header_size + len(data), len(content), len(content),
                       _FILE_EXISTS))
        data += content

    hash_table = [[_HASH_EMPTY, _HASH_EMPTY, 0xFFFF, 0xFFFF, _HASH_EMPTY]
                  for _ in range(hash_size)]
    for block_index, name in enumerate(names):
        slot = hash_string(name, 0) & (hash_size - 1)
        while hash_table[slot][4] != _HASH_EMPTY:
            slot = (slot + 1) & (hash_size - 1)
        hash_table[slot] = [hash_string(name, 1), hash_string(name, 2),
                            0, 0, block_index]

    hash_words = []
    for name_a, name_b, locale, platform, block_index in hash_table:
        hash_words += [name_a, name_b, locale | platform << 16, block_index]
    block_words = [word for block in blocks for word in block]

    hash_offset = header_size + len(data)
    block_offset = hash_offset + hash_size * 16
    archive_size = block_offset + len(blocks) * 16

    out = bytearray(struct.pack(
        "<4sIIHHIIII", b"MPQ\x1a", header_size, archive_size, 0, 3,
        hash_offset, block_offset, hash_size, len(blocks)))
    out += data
    out += struct.pack(f"<{len(hash_words)}I",
                       *_encrypt(hash_words, hash_string("(hash table)", 3)))
    out += struct.pack(f"<{len(block_words)}I",
                       *_encrypt(block_words, hash_string("(block table)", 3)))
    with open(path, "wb") as f:
        f.write(out)


def read_mpq_file(path, name):
    """Return the bytes of an uncompressed file in an MPQ written above."""
    with open(path, "rb") as f:
        data = f.read()
    (magic, _, _, _, _, hash_offset, block_offset, hash_size,
     block_count) = struct.unpack_from("<4sIIHHIIII", data, 0)
    if magic != b"MPQ\x1a":
        raise ValueError(f"{path}: not an MPQ archive")
    hash_words = _decrypt(
        struct.unpack_from(f"<{hash_size * 4}I", data, hash_offset),
        hash_string("(hash table)", 3))
    block_words = _decrypt(
        struct.unpack_from(f"<{block_count * 4}I", data, block_offset),
        hash_string("(block table)", 3))
    name_a, name_b = hash_string(name, 1), hash_string(name, 2)
    slot = hash_string(name, 0) & (hash_size - 1)
    for _ in range(hash_size):
        entry = hash_words[slot * 4:slot * 4 + 4]
        if entry[3] == _HASH_EMPTY:
            break
        if entry[0] == name_a and entry[1] == name_b:
            offset, packed, size, flags = block_words[
                entry[3] * 4:entry[3] * 4 + 4]
            if flags & _FILE_COMPRESSED or packed != size:
                raise ValueError(f"{name}: compressed files not supported")
            return data[offset:offset + size]
        slot = (slot + 1) & (hash_size - 1)
    raise KeyError(name)
