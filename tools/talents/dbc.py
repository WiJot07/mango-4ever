"""Read and write WDBC files (the client database format of WoW 1.12).

A WDBC file is a 20-byte header (magic, record count, field count, record
size, string block size), the records as rows of 4-byte fields, and a string
block. String fields hold an offset into the string block. Standard library
only.
"""

import struct

MAGIC = b"WDBC"


class Dbc:
    """A DBC file held as rows of raw unsigned 32-bit fields."""

    def __init__(self, field_count, rows=None, strings=b"\0"):
        self.field_count = field_count
        self.rows = rows if rows is not None else []
        self._strings = bytearray(strings)
        self._offsets = {}

    @classmethod
    def read(cls, path):
        with open(path, "rb") as f:
            data = f.read()
        magic, count, fields, size, string_size = struct.unpack_from(
            "<4s4I", data, 0)
        if magic != MAGIC:
            raise ValueError(f"{path}: not a WDBC file")
        if size != fields * 4:
            raise ValueError(f"{path}: record size {size} is not "
                             f"{fields} fields of 4 bytes")
        rows = []
        offset = 20
        for _ in range(count):
            rows.append(list(struct.unpack_from(f"<{fields}I", data, offset)))
            offset += size
        strings = data[offset:offset + string_size]
        return cls(fields, rows, strings)

    def write(self, path):
        for row in self.rows:
            if len(row) != self.field_count:
                raise ValueError("row with the wrong number of fields")
        out = bytearray(struct.pack(
            "<4s4I", MAGIC, len(self.rows), self.field_count,
            self.field_count * 4, len(self._strings)))
        for row in self.rows:
            out += struct.pack(f"<{self.field_count}I",
                               *(v & 0xFFFFFFFF for v in row))
        out += self._strings
        with open(path, "wb") as f:
            f.write(out)

    def string(self, offset):
        end = self._strings.index(b"\0", offset)
        return self._strings[offset:end].decode("utf-8")

    def add_string(self, text):
        """Return the offset of text in the string block, adding it if new."""
        if text == "":
            return 0
        if text in self._offsets:
            return self._offsets[text]
        offset = len(self._strings)
        self._strings += text.encode("utf-8") + b"\0"
        self._offsets[text] = offset
        return offset

    def index(self, key_field=0):
        return {row[key_field]: row for row in self.rows}


def as_float(value):
    return struct.unpack("<f", struct.pack("<I", value & 0xFFFFFFFF))[0]


def from_float(value):
    return struct.unpack("<I", struct.pack("<f", value))[0]


def as_int(value):
    return struct.unpack("<i", struct.pack("<I", value & 0xFFFFFFFF))[0]
