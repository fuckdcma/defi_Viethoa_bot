#!/usr/bin/env python3
"""Read-only Defilade v0.1.261 + v0.1.275 localization data QA.

No game, engine, mod loader, network call, or file modification is performed.
A successful run is structural validation, not a semantic or runtime test.
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import unicodedata
from collections import Counter
from pathlib import Path

OLD_PIN = "dfc28a04bafe1feef28fb1a3cd4eb4897f728272"
DELTA_PIN = "34a302106f23f2479962ac802586ffb6253555e1"
NAMES = ("01_Game", "02_UI", "03_Missions", "04_Extra", "05_Review",
         "06_PatchNotes", "07_Custom")
PRINTF = re.compile(r"%(?:%|(?:\d+\$)?[-+ #0]*(?:\*|\d+)?(?:\.(?:\*|\d+))?[bcdeEfgGiosuvxX])")
BRACES = re.compile(r"\{(?:[A-Za-z_][A-Za-z0-9_]*(?::[^{}\n]+)?|\d+)\}")
DOLLAR = re.compile(r"\$[A-Z][A-Z0-9_]*(?![A-Za-z0-9_])")
BBCODE = re.compile(r"\[(?:/)?(?:b|i|u|s|color|font|font_size|url|img|center|right|left|wave|shake|rainbow|outline_size|outline_color|bgcolor|fgcolor)(?:=[^\]]*)?\]", re.I)
NUMBER = re.compile(r"\d+(?:[.,]\d+)*")

class DuplicateKey(ValueError):
    pass

def unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise DuplicateKey(f"Duplicate JSON key: {key[:100]!r}")
        result[key] = value
    return result

def parse(text):
    return json.loads(text, object_pairs_hook=unique_object)

def read_json(path):
    return parse(path.read_text(encoding="utf-8-sig"))

def read_pin(root, pinned, relative, ref):
    if pinned is not None:
        return read_json(pinned / relative)
    try:
        data = subprocess.check_output(
            ["git", "-C", str(root), "show", f"{ref}:{relative}"],
            stderr=subprocess.PIPE)
    except (FileNotFoundError, subprocess.CalledProcessError) as exc:
        raise ValueError(f"Cannot read pinned source {ref}:{relative}; "
                         "use a checkout containing that commit or --pinned-source-dir") from exc
    return parse(data.decode("utf-8-sig"))

def require_string_map(value, path):
    if not isinstance(value, dict) or any(not isinstance(v, str) for v in value.values()):
        raise ValueError(f"Expected a JSON object of string values: {path}")

def format_signature(text):
    """Preserve printf order, named variables, tag order, literal % and edges.

    Natural percentages like '100% is' / '100% là' are not space-flag
    printf conversions. An actual escaped %% is still a format token.
    """
    tokens, literal, i = [], 0, 0
    while True:
        pos = text.find("%", i)
        if pos < 0:
            break
        match = PRINTF.match(text, pos)
        follows_number = pos > 0 and (text[pos-1].isdigit() or text[pos-1] == "}")
        natural_space = pos+1 < len(text) and text[pos+1].isspace() and follows_number
        if match and not natural_space:
            tokens.append(match.group())
            i = match.end()
        else:
            literal += 1
            i = pos+1
    return {
        "printf": tokens, "literal_percent": literal,
        "brace": BRACES.findall(text), "dollar": DOLLAR.findall(text),
        "bbcode": BBCODE.findall(text),
        "leading": re.match(r"^\s*", text).group(),
        "trailing": re.search(r"\s*$", text).group(),
        "newlines": [text.count("\r\n"), text.count("\n"), text.count("\r")],
    }

def differences(key, value):
    source, target = format_signature(key), format_signature(value)
    diff = [field for field in source if source[field] != target[field]]
    if value != unicodedata.normalize("NFC", value):
        diff.append("NFC")
    return diff

def numeric_tokens(text):
    text = BRACES.sub("", BBCODE.sub("", text))
    # Strip conversions but leave literal natural percentages intact.
    text = re.sub(r"%(?:%|[-+0#]*(?:\*|\d+)?(?:\.(?:\*|\d+))?[bcdeEfgGiosuvxX])", "", text)
    return NUMBER.findall(text)

def norm_line(text):
    return " ".join(re.sub(r"^-\s+", "", text.strip()).split()).casefold()

def validate_screenshot_supplement(data, index, catalog):
    """Check data-only additional screenshot candidates without counting them."""
    errors = []
    flat = data["flat_candidates"]
    require_string_map(flat, "flat_candidates")
    existing = {key for key, _ in index.values()} | catalog.keys()
    anchors = data["anchors"]
    if set(flat) != {x["key"] for x in anchors}:
        errors.append({"type":"screenshot_anchor_set_mismatch"})
    for key, value in flat.items():
        if key in existing:
            errors.append({"type":"screenshot_overlap", "key":key})
        if not value or differences(key, value):
            errors.append({"type":"screenshot_format", "key":key})
    for row in [*anchors, *data.get("context_only",[])]:
        key = row.get("key",row.get("english"))
        path, sep, ordinal = row["source"].rpartition(":")
        pair = index.get((path,int(ordinal))) if sep and ordinal.isdecimal() else None
        if pair is None or key.casefold() not in pair[0].casefold():
            errors.append({"type":"screenshot_anchor_stale", "key":key})
    return errors

def validate_remaining_audit(data, index, queue):
    """Prove each residual key and group agrees with the actual blank rows."""
    errors, locations, groups = [], {}, Counter()
    for path, file in data["files"].items():
        local = Counter()
        for ordinal, group, key in file["rows"]:
            loc = (path, ordinal)
            if loc in locations:
                errors.append({"type":"audit_duplicate_row", "path":path, "ordinal":ordinal})
            locations[loc] = group
            local[group] += 1
            if index.get(loc) != (key, ""):
                errors.append({"type":"audit_key_or_value_stale", "path":path, "ordinal":ordinal})
        groups.update(local)
        if file["count"] != len(file["rows"]) or local != file["groups"]:
            errors.append({"type":"audit_file_count_stale", "path":path})
    blank = {loc for loc, (_, val) in index.items() if not val}
    if set(locations) != blank:
        errors.append({"type":"audit_blank_coverage", "missing":len(blank-set(locations)),
                       "stale":len(set(locations)-blank)})
    if data["total"] != len(locations) or groups != data["groups"]:
        errors.append({"type":"audit_total_or_groups_stale"})
    for row in queue["rows"]:
        if locations.get((row["path"],row["ordinal"])) != row["group"]:
            errors.append({"type":"audit_queue_group_stale", "path":row["path"],
                           "ordinal":row["ordinal"]})
    return errors


def validate_progress_files(progress, files):
    """Check all reported per-file counts, not just the aggregate."""
    actual = {row["path"]: (row["total"],row["filled"],row["blank"],row["verbatim"])
              for row in files}
    declared = {row["file"]: (row["total"],row["filled"],row["blank"],row["verbatim_nonblank"])
                for row in progress["files"]}
    errors = []
    if len(declared) != len(progress["files"]) or actual.keys() != declared.keys():
        errors.append({"type":"progress_file_set_stale"})
    for path in actual.keys() & declared.keys():
        if actual[path] != declared[path]:
            errors.append({"type":"progress_file_count_stale", "path":path})
    return errors


def audit(root, pinned=None, check_metadata=True):
    errors, warnings, files, index, primary, duplicates = [], [], [], {}, {}, set()
    catalog, catalog_parts = {}, []
    def issue(kind, **details):
        errors.append({"type": kind, **details})
    def warn(kind, **details):
        warnings.append({"type": kind, **details})
    for name in NAMES:
        for target_dir, src_dir, ref in (("Translated", "Source", OLD_PIN),
                                         ("v0.1.275", "v0.1.275", DELTA_PIN)):
            path = f"{target_dir}/{name}.json"
            source_path = f"{src_dir}/{name}.json"
            source = read_pin(root, pinned, source_path, ref)
            result = read_json(root / path)
            require_string_map(source, source_path)
            require_string_map(result, path)
            if list(source) != list(result):
                issue("key_order_or_set", path=path)
            # Old Source is immutable. Snapshot mode can supply it separately.
            source_in_checkout = root / source_path
            if target_dir == "Translated" and source_in_checkout.is_file():
                current_source = read_json(source_in_checkout)
                if list(current_source.items()) != list(source.items()):
                    issue("old_source_changed", path=source_path)
            for ordinal, (key, value) in enumerate(result.items(), 1):
                index[(path, ordinal)] = (key, value)
                if not value:
                    continue
                flags = differences(key, value)
                if flags:
                    issue("format", path=path, ordinal=ordinal, flags=flags)
                if numeric_tokens(key) != numeric_tokens(value):
                    warn("numeric_review", path=path, ordinal=ordinal)
                if key in primary:
                    duplicates.add(key)
                    if primary[key] != value:
                        issue("conflicting_primary_key", path=path, ordinal=ordinal)
                primary[key] = value
            filled = sum(bool(v) for v in result.values())
            files.append({"path": path, "total": len(result), "filled": filled,
                          "blank": len(result)-filled,
                          "verbatim": sum(bool(v) and k==v for k,v in result.items())})

    context = root / "context"
    for part in sorted((context / "display_catalog").glob("part_*.json")):
        data = read_json(part)
        rel = part.relative_to(root).as_posix()
        require_string_map(data, rel)
        catalog_parts.append({"path": rel, "keys": len(data)})
        for ordinal, (key, value) in enumerate(data.items(), 1):
            if not value:
                issue("empty_catalog_value", path=rel, ordinal=ordinal)
            if key in catalog:
                issue("duplicate_catalog_key", path=rel, ordinal=ordinal)
            catalog[key] = value
            flags = differences(key, value)
            if flags:
                issue("catalog_format", path=rel, ordinal=ordinal, flags=flags)
            if numeric_tokens(key) != numeric_tokens(value):
                warn("catalog_numeric_review", path=rel, ordinal=ordinal)
            if key in primary and primary[key] != value:
                issue("primary_catalog_conflict", path=rel, ordinal=ordinal)
    expected_parts = {f"context/display_catalog/part_{i:02d}.json" for i in range(1,6)}
    actual_parts = {p["path"] for p in catalog_parts}
    if actual_parts != expected_parts:
        issue("catalog_parts", missing=sorted(expected_parts-actual_parts),
              extra=sorted(actual_parts-expected_parts))

    blank = {loc for loc, (_, v) in index.items() if not v}
    summary = {"total": len(index), "filled": len(index)-len(blank), "blank": len(blank),
               "verbatim": sum(bool(v) and k==v for k,v in index.values()),
               "primary_unique_populated": len(primary),
               "exact_duplicate_primary_keys": len(duplicates),
               "catalog_populated": len(catalog), "catalog_overlap": len(primary.keys() & catalog.keys()),
               "combined_unique_nonblank_candidates": len(primary.keys() | catalog.keys())}
    for prefix in ("Translated/", "v0.1.275/"):
        matches = [x for x in files if x["path"].startswith(prefix)]
        summary[prefix.rstrip("/")] = {k: sum(x[k] for x in matches)
                                       for k in ("total","filled","blank","verbatim")}

    metadata = {}
    if check_metadata:
        decisions = read_json(context / "V0275_SOURCE_FORM_DECISIONS.json")
        queue = read_json(context / "V0275_UNDECIDED_QUEUE.json")
        d = [(x[0],x[1]) for x in decisions["rows"]]
        q = [(x["path"],x["ordinal"]) for x in queue["rows"]]
        dset, qset = set(d), set(q)
        if len(d) != len(dset) or len(q) != len(qset):
            issue("duplicate_queue_or_decision")
        if dset & qset:
            issue("queue_decision_overlap", count=len(dset & qset))
        if (dset | qset) != blank:
            issue("blank_partition_mismatch", missing=len(blank-(dset | qset)),
                  stale=len((dset | qset)-blank))
        metadata["source_form_decisions"] = len(dset)
        metadata["undecided"] = len(qset)
        if (decisions.get("total") != len(dset) or queue.get("count") != len(qset) or
                decisions.get("remaining_pending") != len(qset)):
            issue("queue_counts_stale")
        if Counter(x["group"] for x in queue["rows"]) != queue.get("group_counts", {}):
            issue("queue_group_counts_stale")
        if Counter(x["signal"] for x in queue["rows"]) != queue.get("signals", {}):
            issue("queue_signal_counts_stale")
        if Counter(x[2] for x in decisions["rows"]) != decisions.get("counts", {}):
            issue("source_decision_counts_stale")
        progress = read_json(context / "PROGRESS.json")
        ps = progress["summary"]
        for pk, sk in (("total_keys","total"),("filled_keys","filled"),("blank_keys","blank"),
                       ("verbatim_nonblank","verbatim")):
            if ps.get(pk) != summary[sk]:
                issue("progress_count_stale", field=pk, expected=summary[sk], observed=ps.get(pk))
        errors.extend(validate_progress_files(progress, files))
        metadata["progress_file_counts"] = len(files)
        audit_path = context / "V0275_REMAINING_AUDIT.json"
        if audit_path.is_file():
            residual = read_json(audit_path)
            errors.extend(validate_remaining_audit(residual,index,queue))
            metadata["remaining_audit_rows"] = residual["total"]
        manifest = read_json(context / "V0275_DISPLAY_CATALOG_MANIFEST.json")
        preserve = [x["key"] for x in manifest["preserve"]]
        pending = [x["key"] for x in manifest["unresolved"]]
        combined = list(catalog) + preserve + pending
        if [(p["path"],p["keys"]) for p in manifest["parts"]] != [
                (p["path"],p["keys"]) for p in catalog_parts]:
            issue("catalog_manifest_parts_stale")
        for field, want in (("primary_overlap",summary["catalog_overlap"]),
                            ("primary_catalog_value_conflicts",sum(
                                catalog[k] != primary[k] for k in catalog.keys() & primary.keys())),
                            ("combined_unique_nonblank_candidates",summary["combined_unique_nonblank_candidates"])):
            if manifest["qa"].get(field) != want:
                issue("catalog_manifest_qa_stale", field=field,
                      observed=manifest["qa"].get(field), expected=want)
        if len(combined) != len(set(combined)) or len(combined) != manifest["source"]["unique"]:
            issue("catalog_manifest_partition")
        metadata["manifest_preserve"] = len(preserve)
        metadata["manifest_pending"] = len(pending)
        joined = read_json(context / "V0275_JOINED_UI_SUPPLEMENT.json")["rows"]
        metadata["joined_filled"] = 0
        metadata["joined_pending"] = 0
        for number, row in enumerate(joined, 1):
            if not row.get("vi"):
                metadata["joined_pending"] += 1
                continue
            metadata["joined_filled"] += 1
            pieces = [index.get((x["path"], x["ordinal"])) for x in row["segments"]]
            if any(x is None for x in pieces) or (
                    "".join(x[0] for x in pieces) != row["english"] or
                    "".join(x[1] for x in pieces) != row["vi"] or
                    catalog.get(row["english"]) != row["vi"]):
                issue("joined_variant_stale", row=number)
        variants = read_json(context / "V0275_RENDER_VARIANTS.json")["rows"]
        metadata["aligned_variants"] = 0
        for number, row in enumerate(variants, 1):
            if not row["status"].startswith("aligned_existing_line"):
                continue
            metadata["aligned_variants"] += 1
            aligned = False
            for path, ordinal, line, *_ in row["source"]:
                pair = index.get((path, ordinal))
                if pair is None:
                    continue
                en, vi = [s.split("\n") for s in pair]
                if line <= min(len(en),len(vi)) and (
                    norm_line(en[line-1]) == norm_line(row["english"]) and
                    norm_line(vi[line-1]) == norm_line(row["vi"])):
                    aligned = True
            if not aligned or catalog.get(row["english"]) != row["vi"]:
                issue("aligned_variant_stale", row=number)
        dynamic = read_json(context / "V0275_DYNAMIC_DISPLAY_EXAMPLES.json")["examples"]
        templates = [x["possible_source_template"] for x in dynamic if x.get("possible_source_template")]
        metadata["dynamic_templates"] = len(templates)
        for row in templates:
            if index.get((row["path"],row["ordinal"])) != (row["english"],row["vi"]):
                issue("dynamic_source_stale", path=row["path"], ordinal=row["ordinal"])
        plurals = read_json(context / "V0275_PLURAL_RENDER_REVIEW.json")["rows"]
        metadata["plural_templates"] = len(plurals)
        for row in plurals:
            if index.get((row["path"],row["ordinal"])) != (row["template"],row["vi_template"]):
                issue("plural_source_stale", path=row["path"], ordinal=row["ordinal"])
        overrides = read_json(context / "V0275_CONTEXT_OVERRIDES.json")["rows"]
        metadata["context_keys"] = len(overrides)
        metadata["context_overrides"] = sum(len(x["overrides"]) for x in overrides)
        for row in overrides:
            for source in row.get("source", []):
                if index.get((source["path"],source["ordinal"])) != (row["english"],source["vi"]):
                    issue("context_anchor_stale", path=source["path"], ordinal=source["ordinal"])
            contexts = {ref["ctx"] for ref in row["reference"]}
            for ov in row["overrides"]:
                if ov.get("matched_pot_context") and ov["context"] not in contexts:
                    issue("context_reference_invalid", key=row["english"])
        # PENDING is not a translation failure or a test pass.
        import csv
        with (context / "V0275_RUNTIME_CHECKLIST.tsv").open(encoding="utf-8", newline="") as file:
            checks = list(csv.DictReader(file, delimiter="\t"))
        metadata["runtime_checklist"] = dict(Counter(x["runtime_status"] for x in checks))
        exact_filled = exact_blank = other = 0
        for row in checks:
            path, separator, ordinal = row["source_ordinal"].rpartition(":")
            pair = index.get((path, int(ordinal))) if separator and ordinal.isdecimal() else None
            if pair != (row["key_en"], row["vi_candidate"]):
                other += 1
            elif row["vi_candidate"]:
                exact_filled += 1
            else:
                exact_blank += 1
        metadata["runtime_anchors"] = {"exact_filled":exact_filled,
                                       "exact_blank":exact_blank, "other_candidates":other}
        supplement_path = context / "V0277_SCREENSHOT_LABEL_CANDIDATES.json"
        if supplement_path.is_file():
            supplement = read_json(supplement_path)
            errors.extend(validate_screenshot_supplement(supplement,index,catalog))
            metadata["screenshot_flat_candidates_separate"] = len(supplement["flat_candidates"])
            metadata["screenshot_context_candidates_separate"] = len(supplement.get("context_only",[]))
    return {"scope": "STATIC_DATA_ONLY; actual game runtime NOT_TESTED",
            "summary":summary, "files":files, "catalog_parts":catalog_parts,
            "metadata":metadata, "errors":errors, "warnings":warnings}

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path("."), help="Repository root")
    parser.add_argument("--pinned-source-dir", type=Path,
                        help="Optional trusted local snapshot of both pinned source versions; otherwise git show")
    parser.add_argument("--data-only", action="store_true",
                        help="Skip progress/queue/context checks while preparing a batch")
    parser.add_argument("--json", action="store_true", help="Print machine-readable QA report")
    args=parser.parse_args()
    try:
        report=audit(args.root.resolve(), args.pinned_source_dir, not args.data_only)
    except (ValueError, OSError, KeyError, TypeError, IndexError) as exc:
        print(f"QA INPUT ERROR: {exc}", file=sys.stderr)
        return 2
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print(report["scope"])
        for key, value in report["summary"].items():
            print(f"{key}: {value}")
        print(f"Errors: {len(report['errors'])}; numeric review flags: {len(report['warnings'])}")
        for error in report["errors"][:20]:
            print(error)
        if report["metadata"]:
            print("Metadata:", report["metadata"])
    return 1 if report["errors"] else 0

if __name__ == "__main__":
    raise SystemExit(main())
