#!/usr/bin/env python3
"""Checks every tasks/<id>/ folder and writes index.json (ddmplus Composer reads it from a release).

  python3 tools/build-index.py           write index.json
  python3 tools/build-index.py --check   fail if index.json is missing or out of date (CI)
"""
import hashlib, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TASKS = ROOT / "tasks"
ID = re.compile(r"^[a-z0-9][a-z0-9-]{1,62}$")
META_KEYS = {"summary", "tags", "mdm", "needs", "minVersion", "status", "testedOn", "sources", "author"}
SECRETISH = re.compile(r"(?i)(password|passwd|api[_-]?key|secret|token|bearer)\s*[:=]\s*['\"]?[A-Za-z0-9+/_-]{8,}")
errors = []


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def check(folder):
    tid = folder.name
    where = f"tasks/{tid}"
    if not ID.match(tid):
        errors.append(f"{where}: folder name must be lowercase letters, digits and dashes")
    for name in ("task.json", "meta.json", "README.md"):
        if not (folder / name).is_file():
            errors.append(f"{where}: {name} missing")
    try:
        task = json.loads((folder / "task.json").read_text())
        meta = json.loads((folder / "meta.json").read_text())
    except Exception as error:
        errors.append(f"{where}: {error}")
        return None
    if not isinstance(task, dict) or task.get("id") != tid:
        errors.append(f"{where}: task.json must be one task object whose id is '{tid}'")
    if not task.get("actions"):
        errors.append(f"{where}: the task has no actions")
    unknown = set(meta) - META_KEYS
    if unknown:
        errors.append(f"{where}: unknown meta.json keys {sorted(unknown)}")
    for key in ("summary", "minVersion", "status"):
        if not isinstance(meta.get(key), str) or not meta.get(key):
            errors.append(f"{where}: meta.json needs '{key}'")
    if meta.get("status") not in ("draft", "validated", "tested"):
        errors.append(f"{where}: status must be 'draft', 'validated' or 'tested'")
    if meta.get("status") == "tested" and not meta.get("testedOn"):
        errors.append(f"{where}: a tested example says where (testedOn)")
    referenced = set(re.findall(r"payloads/[A-Za-z0-9._-]+", json.dumps(task)))
    files = sorted(p for p in folder.rglob("*") if p.is_file() and p.name != ".DS_Store")
    present = {str(p.relative_to(folder)) for p in files if p.parts[-2] == "payloads"}
    for missing in sorted(referenced - present):
        errors.append(f"{where}: {missing} is used but not in the folder")
    for extra in sorted(present - referenced):
        errors.append(f"{where}: {extra} is not used by the task")
    for path in files:
        if path.stat().st_size > 256 * 1024:
            errors.append(f"{where}: {path.name} is larger than 256 KB")
        text = path.read_text(errors="ignore")
        if SECRETISH.search(text):
            errors.append(f"{where}: {path.name} looks like it contains a secret")
    return {
        "id": tid,
        "name": task.get("name", tid),
        "summary": meta.get("summary", ""),
        "tags": meta.get("tags", []),
        "mdm": meta.get("mdm", ["any"]),
        "needs": meta.get("needs", []),
        "minVersion": meta.get("minVersion", ""),
        "status": meta.get("status", ""),
        "testedOn": meta.get("testedOn"),
        "files": {str(p.relative_to(folder)): sha256(p) for p in files},
    }


def main():
    entries = [e for e in (check(f) for f in sorted(TASKS.iterdir()) if f.is_dir()) if e]
    if errors:
        print("\n".join(errors), file=sys.stderr)
        sys.exit(1)
    for entry in entries:
        if entry["testedOn"] is None:
            del entry["testedOn"]
    text = json.dumps({"formatVersion": 1, "tasks": entries}, indent=2, sort_keys=False) + "\n"
    index = ROOT / "index.json"
    if "--check" in sys.argv:
        if not index.exists() or index.read_text() != text:
            print("index.json is out of date: run python3 tools/build-index.py and commit it", file=sys.stderr)
            sys.exit(1)
        print(f"index.json is current ({len(entries)} tasks)")
    else:
        index.write_text(text)
        print(f"wrote index.json ({len(entries)} tasks)")


main()
