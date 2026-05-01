---
name: references
description: Reference material for the secure-ide-skill-duplication toolkit folder. Use when you need guidance on custom instruction structure, prompt-context security, or AI workflow risks in the IDE.
source: https://github.com/github/docs/tree/main/content/copilot/concepts/prompting/response-customization.md
---

# Secure IDE Skill Duplication References

Reference notes for building or reviewing IDE customization safely.

## GitHub Signals

- GitHub Docs recommends keeping custom instructions short, broadly applicable, and split across focused files instead of one overloaded document
- Prompt and custom instruction files become model context, so they should never include secrets, private customer data, or brittle external dependencies
- GitHub's agent-risk guidance explicitly calls out prompt injection and treats untrusted repository content as hostile input

## Use This Folder To Capture

- safe examples of repository custom instructions and prompt files
- review checklists for secret leakage, private context duplication, and over-broad instructions
- mitigations for prompt injection, unsafe external context, and hidden workflow assumptions

## Review Checklist

- remove credentials, tokens, customer data, and internal-only examples before copying skill content
- keep instructions self-contained and scoped to a clear purpose
- prefer multiple focused files over one mixed policy document
- verify how a file will be injected into context before duplicating it across repos
