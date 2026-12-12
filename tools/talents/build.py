"""Build Forever-style talent trees for a 1.12.1 client and a VMaNGOS server.

Reads the stock Talent.dbc and Spell.dbc that the server extracted from your
own client, applies a tree spec (data/rogue.json) and writes:

  OUT/client/patch-3.MPQ        goes in the client's Data folder
  OUT/server/Talent.dbc         replaces the server's extracted Talent.dbc
  OUT/server/<name>.sql         goes in storage/database/custom-sql/

No game data is stored in this repository: everything is built from the
files on your own machine. Standard library only.

Usage:
  python -I tools/talents/build.py --dbc DIR --out DIR [--spec FILE]
"""

import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from dbc import Dbc, from_float  # noqa: E402
from mpq import read_mpq_file, write_mpq  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))

# Spell.dbc (1.12.1, 173 fields) index of each spell_template column the
# specs may change. Float columns are listed in FLOAT_FIELDS.
SPELL_FIELDS = {
    "school": 1, "category": 2, "dispel": 4, "attributes": 6, "attributesEx": 7,
    "attributesEx2": 8, "attributesEx3": 9, "attributesEx4": 10,
    "stances": 11, "castingTimeIndex": 18, "recoveryTime": 19,
    "categoryRecoveryTime": 20, "procFlags": 24, "procChance": 25,
    "procCharges": 26, "baseLevel": 28, "spellLevel": 29,
    "durationIndex": 30, "powerType": 31, "manaCost": 32, "rangeIndex": 36,
    "stackAmount": 39,
    "equippedItemClass": 58, "equippedItemSubClassMask": 59,
    "spellIconId": 117, "startRecoveryCategory": 157,
    "startRecoveryTime": 158, "spellFamilyName": 160, "dmgClass": 164,
    "preventionType": 165,
}
# spell_template columns the client's Spell.dbc has no slot for.
SQL_ONLY = {"customFlags", "script_name"}
# The 64-bit family flags are two Spell.dbc slots (low half, high half).
FAMILY_FLAGS_SLOT = 161
# Spell.dbc stores effect item masks (spell modifier targets) as 32 bits,
# and the client does not read them; only the server uses the full value.
ITEM_TYPE_COLUMNS = {f"effectItemType{n}" for n in (1, 2, 3)}
for _i in range(3):
    _n = _i + 1
    SPELL_FIELDS.update({
        f"effect{_n}": 61 + _i,
        f"effectDieSides{_n}": 64 + _i,
        f"effectBaseDice{_n}": 67 + _i,
        f"effectBasePoints{_n}": 76 + _i,
        f"effectDicePerLevel{_n}": 70 + _i,
        f"effectRealPointsPerLevel{_n}": 73 + _i,
        f"effectImplicitTargetA{_n}": 82 + _i,
        f"effectImplicitTargetB{_n}": 85 + _i,
        f"effectApplyAuraName{_n}": 91 + _i,
        f"effectItemType{_n}": 103 + _i,
        f"effectMiscValue{_n}": 106 + _i,
        f"effectTriggerSpell{_n}": 109 + _i,
        f"effectPointsPerComboPoint{_n}": 112 + _i,
    })
FLOAT_FIELDS = {f"effectPointsPerComboPoint{n}" for n in (1, 2, 3)} | {
    f"effectRealPointsPerLevel{n}" for n in (1, 2, 3)}
SPELL_NAME, SPELL_RANK, SPELL_DESC = 120, 129, 138

TALENT_FIELDS = 21
MAX_RANKS = 9


def load_json(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def forever_text(forever):
    """Map talent name to its list of per-rank tooltip texts."""
    return {t["name"]: t["desc"]
            for tree in forever["trees"] for t in tree["talents"]}


def tooltip(talent, rank_index, texts):
    lines = texts.get(talent["name"])
    if not lines:
        raise SystemExit(f"{talent['name']}: no tooltip text in the "
                         "Forever data")
    text = lines[rank_index]
    if talent["status"] == "placeholder":
        return "Not working on this server yet.\n\n" + text
    if talent["status"] == "part":
        return text + "\n\nNot on this server yet: " + talent["missing"] + "."
    return text


def plan_spells(spec, texts):
    """Return a list of spell changes, one per talent rank."""
    changes = []
    for talent in spec["talents"]:
        ranks = talent["ranks"]
        for index, rank in enumerate(ranks):
            change = {
                "talent": talent["name"],
                "name": talent["name"],
                "rank": f"Rank {index + 1}" if len(ranks) > 1 else "",
                "description": tooltip(talent, index, texts),
                "set": dict(rank.get("set", {})),
            }
            if "spell" in rank:
                change.update(id=rank["spell"], template=rank["spell"],
                              new=False)
            elif "clone" in rank:
                change.update(id=rank["new"], template=rank["clone"],
                              new=True)
            else:
                change.update(id=rank["new"],
                              template=spec["placeholder_clone"], new=True)
                change["set"] = {**spec["placeholder_set"],
                                 "spellIconId": talent["icon"],
                                 **change["set"]}
            if "name" in change["set"]:
                change["name"] = change["set"].pop("name")
            changes.append(change)
    # Spells that are not talents (new abilities, triggered spells).
    for extra in spec.get("spells", []):
        changes.append({
            # The key must differ from every talent's name: a spell filed
            # under a talent's name would become one of its ranks.
            "talent": extra["name"] + " (spell)", "name": extra["name"],
            "rank": extra.get("rank", ""),
            "description": extra.get("description", ""),
            "set": dict(extra.get("set", {})), "id": extra["new"],
            "template": extra["clone"], "new": True})
    ids = [c["id"] for c in changes]
    if len(ids) != len(set(ids)):
        raise SystemExit("a spell id is used by two ranks")
    return changes


def build_spell_dbc(spell_dbc, changes):
    rows = spell_dbc.index()
    for change in changes:
        if change["template"] not in rows:
            raise SystemExit(f"spell {change['template']} is not in "
                             "Spell.dbc")
        if change["new"]:
            if change["id"] in rows:
                raise SystemExit(f"new spell id {change['id']} is already "
                                 "in Spell.dbc")
            row = list(rows[change["template"]])
            row[0] = change["id"]
            spell_dbc.rows.append(row)
            rows[change["id"]] = row
        row = rows[change["id"]]
        for column, value in change["set"].items():
            if column in SQL_ONLY:
                continue
            if column == "spellFamilyFlags":
                row[FAMILY_FLAGS_SLOT] = value & 0xFFFFFFFF
                row[FAMILY_FLAGS_SLOT + 1] = value >> 32
                continue
            index = SPELL_FIELDS[column]
            if column in ITEM_TYPE_COLUMNS and not isinstance(value, dict):
                row[index] = value & 0xFFFFFFFF
            elif isinstance(value, dict):
                row[index] = row[SPELL_FIELDS[value["copy"]]]
            elif column in FLOAT_FIELDS:
                row[index] = from_float(value)
            else:
                row[index] = value
        row[SPELL_NAME] = spell_dbc.add_string(change["name"])
        row[SPELL_RANK] = spell_dbc.add_string(change["rank"])
        row[SPELL_DESC] = spell_dbc.add_string(change["description"])
    spell_dbc.rows.sort(key=lambda r: r[0])


def build_talent_dbc(talent_dbc, spec, spell_ids):
    class_tabs = set(spec["tabs"].values())
    stock_flags = {r[0]: r[19] for r in talent_dbc.rows if r[1] in class_tabs}
    # Keep the stock row order: the client lists a tree's talents from its
    # rows, so the class's rows go back where they were, grouped by tree.
    first = next(i for i, r in enumerate(talent_dbc.rows)
                 if r[1] in class_tabs)
    others = [r for r in talent_dbc.rows if r[1] not in class_tabs]
    insert_at = sum(1 for r in talent_dbc.rows[:first]
                    if r[1] not in class_tabs)
    talent_dbc.rows = others
    class_rows = []
    by_name = {t["name"]: t for t in spec["talents"]}
    used = {r[0] for r in talent_dbc.rows}
    places = set()
    for talent in spec["talents"]:
        if talent["talent_id"] in used:
            raise SystemExit(f"{talent['name']}: talent id "
                             f"{talent['talent_id']} is already used")
        used.add(talent["talent_id"])
        place = (talent["tree"], talent["row"], talent["col"])
        if place in places:
            raise SystemExit(f"{talent['name']}: two talents at {place}")
        places.add(place)
        ranks = spell_ids[talent["name"]]
        if len(ranks) != len(talent["ranks"]):
            raise SystemExit(f"{talent['name']}: {len(ranks)} spells found "
                             f"for {len(talent['ranks'])} ranks")
        if len(ranks) > MAX_RANKS:
            raise SystemExit(f"{talent['name']}: too many ranks")
        row = [0] * TALENT_FIELDS
        row[0] = talent["talent_id"]
        row[1] = spec["tabs"][talent["tree"]]
        row[2] = talent["row"] - 1
        row[3] = talent["col"] - 1
        row[4:4 + len(ranks)] = ranks
        row[19] = stock_flags.get(talent["talent_id"], 0)
        if "req" in talent:
            req_name, req_rank = talent["req"]
            required = by_name[req_name]
            if required["tree"] != talent["tree"]:
                raise SystemExit(f"{talent['name']}: requirement in "
                                 "another tree")
            if not 1 <= req_rank <= len(required["ranks"]):
                raise SystemExit(f"{talent['name']}: {req_name} has no "
                                 f"rank {req_rank}")
            row[13] = required["talent_id"]
            row[16] = req_rank - 1
        class_rows.append(row)
    tab_order = list(spec["tabs"].values())
    class_rows.sort(key=lambda r: (tab_order.index(r[1]), r[2], r[3]))
    talent_dbc.rows[insert_at:insert_at] = class_rows


def sql_value(value):
    if isinstance(value, dict):
        return f"`{value['copy']}`"
    if isinstance(value, str):
        escaped = (value.replace("\\", "\\\\").replace("'", "\\'")
                   .replace("\n", "\\n"))
        return f"'{escaped}'"
    return str(value)


def sql_assignments(change):
    values = {**change["set"], "name": change["name"],
              "nameSubtext": change["rank"],
              "description": change["description"]}
    return ", ".join(f"`{column}` = {sql_value(value)}"
                     for column, value in values.items())


def build_sql(changes, spec_name, extra_sql=()):
    lines = [
        f"-- Forever-style talent trees ({spec_name}), generated by "
        "tools/talents/build.py.",
        "-- Safe to run more than once: it rewrites the same rows each time.",
        "",
    ]
    for change in changes:
        lines.append(f"-- {change['talent']} {change['rank']}".rstrip())
        if change["new"]:
            lines += [
                f"DELETE FROM `spell_template` WHERE `entry` = "
                f"{change['id']};",
                "DROP TEMPORARY TABLE IF EXISTS `tmp_talent_spell`;",
                "CREATE TEMPORARY TABLE `tmp_talent_spell` AS SELECT * FROM "
                f"`spell_template` WHERE `entry` = {change['template']} "
                "ORDER BY `build` DESC LIMIT 1;",
                f"UPDATE `tmp_talent_spell` SET `entry` = {change['id']}, "
                f"{sql_assignments(change)};",
                "INSERT INTO `spell_template` SELECT * FROM "
                "`tmp_talent_spell`;",
                "DROP TEMPORARY TABLE `tmp_talent_spell`;",
            ]
        else:
            lines.append(f"UPDATE `spell_template` SET "
                         f"{sql_assignments(change)} WHERE `entry` = "
                         f"{change['id']};")
        lines.append("")
    if extra_sql:
        lines.append("-- Extra rows from the spec (trainers, procs).")
        lines += list(extra_sql)
        lines.append("")
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--dbc", required=True,
                        help="folder with the stock Talent.dbc and Spell.dbc")
    parser.add_argument("--talent", help="stock Talent.dbc to build from "
                        "(default: the one in --dbc); use your backup once "
                        "the built file is installed")
    parser.add_argument("--out", required=True, help="output folder")
    parser.add_argument("--spec", default=os.path.join(HERE, "data",
                                                       "rogue.json"))
    parser.add_argument("--forever", default=os.path.join(
        HERE, "data", "forever-rogue-talents.json"))
    args = parser.parse_args()

    spec = load_json(args.spec)
    for name in spec.get("include", []):
        extra = load_json(os.path.join(os.path.dirname(args.spec), name))
        spec.setdefault("spells", []).extend(extra.get("spells", []))
        spec.setdefault("sql", []).extend(extra.get("sql", []))
    texts = forever_text(load_json(args.forever))
    changes = plan_spells(spec, texts)

    spell_ids = {}
    for change in changes:
        spell_ids.setdefault(change["talent"], []).append(change["id"])

    spell_dbc = Dbc.read(os.path.join(args.dbc, "Spell.dbc"))
    talent_dbc = Dbc.read(args.talent
                          or os.path.join(args.dbc, "Talent.dbc"))
    if spell_dbc.field_count != 173 or talent_dbc.field_count != 21:
        raise SystemExit("these DBC files are not from a 1.12.1 client")
    new_spells = {c["id"] for c in changes if c["new"]}
    if any(spell in new_spells for row in talent_dbc.rows
           for spell in row[4:13]):
        raise SystemExit("this Talent.dbc already holds built talents; pass "
                         "the stock file with --talent (see README)")
    build_spell_dbc(spell_dbc, changes)
    build_talent_dbc(talent_dbc, spec, spell_ids)

    client_dir = os.path.join(args.out, "client")
    server_dir = os.path.join(args.out, "server")
    os.makedirs(client_dir, exist_ok=True)
    os.makedirs(server_dir, exist_ok=True)

    talent_path = os.path.join(server_dir, "Talent.dbc")
    talent_dbc.write(talent_path)
    spell_path = os.path.join(args.out, "Spell.dbc")
    spell_dbc.write(spell_path)
    with open(talent_path, "rb") as f:
        talent_bytes = f.read()
    with open(spell_path, "rb") as f:
        spell_bytes = f.read()
    os.remove(spell_path)

    mpq_path = os.path.join(client_dir, "patch-3.MPQ")
    write_mpq(mpq_path, {"DBFilesClient\\Talent.dbc": talent_bytes,
                         "DBFilesClient\\Spell.dbc": spell_bytes})
    if (read_mpq_file(mpq_path, "DBFilesClient\\Talent.dbc") != talent_bytes
            or read_mpq_file(mpq_path, "DBFilesClient\\Spell.dbc")
            != spell_bytes):
        raise SystemExit("the patch file did not read back correctly")

    spec_name = os.path.splitext(os.path.basename(args.spec))[0]
    sql_path = os.path.join(server_dir, f"talents-{spec_name}.sql")
    with open(sql_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(build_sql(changes, spec_name, spec.get("sql", ())))

    counts = {}
    for talent in spec["talents"]:
        counts[talent["status"]] = counts.get(talent["status"], 0) + 1
    new_spells = sum(1 for c in changes if c["new"])
    print(f"{len(spec['talents'])} talents ({counts}), "
          f"{len(changes)} rank spells, {new_spells} new.")
    print(f"client: {mpq_path}")
    print(f"server: {talent_path}")
    print(f"server: {sql_path}")


if __name__ == "__main__":
    main()
