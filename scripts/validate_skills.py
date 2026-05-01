#!/usr/bin/env python3
from pathlib import Path
import sys

try:
    import yaml
except ImportError:
    print("Missing dependency: pyyaml")
    sys.exit(1)

ROOT = Path(__file__).resolve().parents[1]
SKILLS_DIR = ROOT / "skills"

required_fields = ["name", "description"]

def parse_frontmatter(path: Path):
    text = path.read_text(encoding="utf-8")
    if not text.startswith("---\n"):
      return None, "Missing frontmatter block"

    parts = text.split("---\n", 2)
    if len(parts) < 3:
        return None, "Malformed frontmatter block"

    raw_yaml = parts[1]
    try:
        data = yaml.safe_load(raw_yaml) or {}
    except yaml.YAMLError as e:
        return None, f"Invalid YAML: {e}"

    return data, None

def is_leaf_folder(folder: Path) -> bool:
    return not any(child.is_dir() for child in folder.iterdir())

def main():
    errors = []

    for folder in SKILLS_DIR.rglob("*"):
        if not folder.is_dir():
            continue
        if folder == SKILLS_DIR:
            continue
        if not is_leaf_folder(folder):
            continue

        skill_md = folder / "SKILL.md"
        if not skill_md.exists():
            errors.append(f"Missing SKILL.md in: {folder}")
            continue

        data, err = parse_frontmatter(skill_md)
        if err:
            errors.append(f"{skill_md}: {err}")
            continue

        for field in required_fields:
            if field not in data or not str(data[field]).strip():
                errors.append(f"{skill_md}: missing required field '{field}'")

    if errors:
        print("Validation failed:")
        for e in errors:
            print(" -", e)
        sys.exit(1)

    print("Validation passed.")

if __name__ == "__main__":
    main()