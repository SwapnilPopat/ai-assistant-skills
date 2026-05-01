# Copilot Skills

Reusable Git-tracked Copilot skills for use across multiple devices.

See [CONTRIBUTING.md](./CONTRIBUTING.md) for the rules on adding or extending skills.

## Why this repo exists

This repository is designed for developers, designers, product managers, and other professionals who want to enhance their workflows with reusable, role-specific skills. It solves the problem of fragmented skill management by providing a centralized, Git-tracked collection of skills that can be easily synced across multiple tools and platforms.

### Who is this for?
- Developers (frontend, backend, full-stack, DevOps, etc.)
- Designers (UI/UX, design systems, prototyping, etc.)
- Product managers (strategy, analytics, requirements, etc.)
- QA engineers (automation, performance testing, etc.)
- Architects and tech leads

### What problem does it solve?
Managing and sharing reusable skills across tools like Copilot, Antigravity IDE, Claude Desktop, and Codex can be challenging. This repo provides a structured, role-based collection of skills that can be easily synced to your preferred tools.

### Supported tools/platforms
- GitHub Copilot
- Antigravity IDE
- Claude Desktop
- Codex

### Quick start in 3 steps
1. Clone this repo anywhere on your disk.
2. Run the sync script for your OS:
   - Windows: `scripts/sync-skills.ps1`
   - macOS/Linux: `scripts/sync-skills.sh`
3. Start using the synced skills in your preferred tool.

## Default target locations

These scripts sync skills from this repo into user skills folders for Copilot, Antigravity IDE, Claude Desktop, and Codex:

- Windows:
  - `%USERPROFILE%\\.copilot\\skills`
  - `%USERPROFILE%\\.antigravity\\skills`
  - `%USERPROFILE%\\.claude\\skills`
  - `%USERPROFILE%\\.codex\\skills`
- macOS/Linux:
  - `~/.copilot/skills`
  - `~/.antigravity/skills`
  - `~/.claude/skills`
  - `~/.codex/skills`

By default, missing target folders are created automatically.

## Repository layout

```text
copilot-skills/
  skills/
    <role>/
      <skill-name>/
        SKILL.md
        references/
      <category>/
        <skill-name>/
          SKILL.md
          references/
    api-key-required/
      <vendor>/
        <vendor>-<skill-name>/
          SKILL.md
          references/
  scripts/
    sync-skills.ps1
    sync-skills.sh
```

The sync scripts discover skill roots recursively by finding folders that contain `SKILL.md` and are not nested inside another skill folder. Nested support folders such as `references/` and `examples/` stay bundled with their parent skill when synced.

Because target skill folders are flat (for example `~/.copilot/skills/<skill-name>`), every synced skill folder name must be unique across the repo.

## Visual Repository Map

```mermaid
graph TD
    A[Root: copilot-skills] --> B[skills/]
    B --> B1[architect/]
    B --> B2[backend/]
    B --> B3[cloud/]
    B --> B4[designer/]
    B --> B5[engineer/]
    B --> B6[frontend/]
    B --> B7[product-manager/]
    B --> B8[qa-engineer/]
    B --> B9[sdlc/]
    B --> B10[security/]
    B --> B11[tech-lead/]
    B --> B12[api-key-required/]
    B --> B13[data/]
    A --> C[scripts/]
    C --> C1[sync-skills.ps1]
    C --> C2[sync-skills.sh]
```

This visual map provides a high-level overview of the repository structure, making it easier to navigate.

## Role categories and special collections

- `skills/architect/` — architecture and system design skills (including imported architect collection)
- `skills/backend/` — backend engineering skills for server-side application design and implementation
- `skills/cloud/` — cloud architecture and platform-specific skills
- `skills/data/` — data engineering, MLOps, and LLM engineering skills
- `skills/designer/` — UX, UI, design systems, research, and design operations skills
- `skills/engineer/` — implementation, debugging, APIs, testing, and DevOps engineering skills
- `skills/frontend/` — frontend-focused skills (for example Angular)
- `skills/product-manager/` — discovery, strategy, requirements, analytics, and launch skills
- `skills/qa-engineer/` — QA strategy, automation, API/performance/accessibility testing skills
- `skills/sdlc/` — cross-role SDLC workflow and phase-gate skills
- `skills/security/` — threat modeling, AppSec, compliance, incident response, SecOps skills
- `skills/tech-lead/` — technical planning, review leadership, process, and team development skills
- `skills/api-key-required/` — skills that require vendor API keys or tokens, grouped by vendor (for example `openai`, `claudeai`, `cloudflare`, `render`)

For `skills/api-key-required/`, keep skill folder names vendor-prefixed (for example `openai-transcribe`) to preserve global uniqueness in flat sync targets.

The previous standalone `testing` role was consolidated into `qa-engineer` to avoid overlap.


## First setup on a new device

1. Clone this repo anywhere on disk.
2. Run the sync script for your OS.
3. Reload VS Code window.

### Windows

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\sync-skills.ps1
```

### macOS/Linux

```bash
bash ./scripts/sync-skills.sh
```

## Daily update flow on each device

```bash
git pull
```

Then run your OS sync script again and reload VS Code.

## Optional custom target(s)

You can override the default target list and sync to one or more explicit folders.

### Windows

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\sync-skills.ps1 -TargetRoots "$HOME\.copilot\skills","$HOME\.claude\skills","$HOME\.codex\skills"
```

### macOS/Linux

```bash
bash ./scripts/sync-skills.sh "" "$HOME/.copilot/skills" "$HOME/.claude/skills" "$HOME/.codex/skills"
```

## Optional existing-only mode

Use this mode to sync only into targets that already exist and skip missing ones.

### Windows

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\sync-skills.ps1 -ExistingOnly
```

### macOS/Linux

```bash
bash ./scripts/sync-skills.sh --existing-only
```

## Optional clean mode

Clean mode mirrors the repo to the target folder and removes stale skill folders not present in this repo.

### Windows

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\sync-skills.ps1 -Clean
```

### macOS/Linux

```bash
bash ./scripts/sync-skills.sh --clean
```

## Add a new skill

1. Create folder under `skills/<role>/<new-skill-name>/`.
2. If the skill requires a vendor API key/token, use `skills/api-key-required/<vendor>/<vendor>-<new-skill-name>/`.
3. Optional: use a deeper category path like `skills/<role>/<category>/<new-skill-name>/`.
4. Ensure the final skill folder name is unique across the entire repo.
5. Add `SKILL.md` and any referenced docs.
6. Commit and push.
7. Pull + sync on other devices.

## License

This repository is licensed under the MIT License. See [LICENSE](LICENSE).

Original repo-authored material in this repository is covered by that MIT license.

Some skills include imported or adapted third-party content from the upstream sources referenced in the relevant `SKILL.md`, `README.md`, or `references/` files. That imported content keeps its original upstream license and attribution terms. If an upstream notice differs from this repository's MIT license, the upstream notice controls for the imported material.
