# Contributing

This repository is a collection of reusable Copilot-style skills. The sync scripts discover every `SKILL.md` anywhere under `skills/` and sync the containing folder into flat target directories such as `~/.copilot/skills/<skill-name>`. That flat sync model drives most of the rules below.

## Add A New Skill

1. Pick the right location.
   - Standard skills belong under `skills/<role>/<skill-name>/`.
   - If you need an extra grouping layer, use `skills/<role>/<category>/<skill-name>/`.
   - Skills that require third-party credentials belong under `skills/api-key-required/<vendor>/<vendor>-<skill-name>/`.
2. Choose a globally unique final folder name.
   - The final folder name is what gets synced into flat target folders.
   - If two skills end with the same folder name, they will collide when synced.
3. Create `SKILL.md` in the new skill folder.
4. Add any supporting Markdown files the skill needs, such as `README.md`, `template.md`, or example artifacts.
5. Update the nearest `INDEX.md` so the new skill is discoverable when browsing the repo.
6. Run validation before opening a PR:

```bash
python scripts/validate_skills.py
```

## Naming Rules

- Use lowercase kebab-case for skill folder names.
- Make the frontmatter `name` match the final folder name unless you have a deliberate compatibility reason not to.
- Keep final folder names globally unique across the entire repository.
- For API-key skills, prefix the folder name with the vendor, for example `openai-transcribe` or `cloudflare-deploy`.
- Prefer specific names over generic ones. `examples`, `references`, and `template` are acceptable only when they are intentionally separate nested skills, not as top-level reusable skills.

## File Format Expectations

- Every leaf skill folder must contain a valid `SKILL.md`.
- `SKILL.md` must begin with a YAML frontmatter block delimited by `---`.
- The validator currently requires these frontmatter fields:
  - `name`
  - `description`
- Common optional fields already used in the repo include:
  - `source`
  - `risk`
  - `date_added`
- After the frontmatter, use normal Markdown for the skill content.
- Start with a clear H1 and keep the body action-oriented. A contributor should be able to tell when to use the skill and what outcome it drives.
- Prefer storing supporting docs as files in the skill folder root.
- Be careful with nested folders such as `examples/` or `references/`: if a nested folder is a leaf directory, the validator will treat it as a skill folder. If you create one intentionally, it needs its own valid `SKILL.md` and it will be synced as a separate skill.

Minimal example:

```md
---
name: my-skill
description: Short explanation of what the skill does, when to use it, and the expected outcome.
source: self
---

# My Skill

Brief operating instructions, checks, and references.
```

## Review Checklist

- The skill is in the correct role, category, or vendor path.
- The final folder name is unique across the repo.
- The folder and frontmatter `name` follow the naming rules.
- `SKILL.md` has valid frontmatter and a clear `description`.
- Supporting files are in the right place and do not accidentally create unintended leaf skill folders.
- The nearest `INDEX.md` is updated.
- Imported or adapted content is attributed correctly and allowed by its license or terms.
- The skill contains no secrets, credentials, proprietary content, or copied material with unclear rights.
- `python scripts/validate_skills.py` passes locally.

## License And Attribution For Imported Content

- Only import or adapt external content when the source license or terms permit redistribution in this repository.
- Always record the canonical origin in the `source` frontmatter field. Use `source: self` for original work.
- If the source license requires attribution, notice text, or share-alike terms, include the required notice in the skill folder, usually in `README.md` or another adjacent Markdown file.
- If the source terms are unclear, incompatible, or prohibit redistribution, do not copy the content into this repo. Write an original skill that references the public source instead.
- Prefer adaptation and summarization over large verbatim copies.
- Preserve any required attribution when updating imported skills, and do not remove upstream notices that are needed for compliance.

## Pull Request Notes

- Keep each PR scoped to a small number of skills when possible.
- In the PR description, call out whether the skill is original or adapted and list any external sources used.
- If you add imported material, include the license or terms check you performed.