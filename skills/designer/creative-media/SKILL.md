---
name: creative-media
description: Generative media, visual creation, and AI-assisted content workflows. Use when turning briefs into image, video, or mixed-media concepts and handing them off for production.
source: https://github.com/microsoft/generative-ai-for-beginners/tree/main/09-building-image-applications
---

# Creative Media

GitHub-informed guidance for AI-assisted visual ideation, iteration, and production handoff.

## When to Use

- Turn a creative brief into promptable visual directions
- Explore multiple concepts quickly before committing to manual production
- Define style, audience, safety, and brand guardrails for generated assets
- Hand generated media to design, motion, or marketing teams with enough provenance to reproduce it

## Coverage Areas

### Ideation And Prompt Design

- Translate a brief into subject, composition, medium, lighting, and reference cues
- Use iterative prompting and variation passes instead of expecting the first result to be final
- Separate concept prompts from polish prompts so direction and execution can be reviewed independently

### Production Workflow

- Choose when to generate from scratch, edit an existing asset, or create controlled variations
- Record prompts, seeds, masks, and post-processing steps so work can be reproduced later
- Review outputs for composition, legibility, brand fit, and audience suitability before handoff

### Guardrails

- Use metaprompts or system constraints for safety, audience, orientation, and aspect ratio requirements
- Check ownership, attribution, and policy limits before publishing generated media
- Treat generated assets as drafts that still require human review before release

## Stack Baseline (2026)

| Capability | Tool / Practice |
| --- | --- |
| Image generation | OpenAI Images (gpt-image-1), Google Imagen 3, Adobe Firefly 3, Midjourney v7, Stable Diffusion 3.5 / Flux |
| Controlled edits | Inpainting / outpainting, ControlNet, reference-image conditioning |
| Video generation | OpenAI Sora, Google Veo 2/3, Runway Gen-3 / Gen-4, Pika 2.0 |
| Motion + comp | After Effects, DaVinci Resolve, Cavalry, Rive |
| Provenance | C2PA Content Credentials, signed manifests, watermarking (SynthID) |
| Asset DAM | Frame.io, Brandfolder, Bynder; Adobe Creative Cloud Libraries |
| Brand fit | Custom style models / IP-Adapter; locked seed + reference set |
| Review + handoff | Figma + FigJam moodboards, Loom rationale, prompt log in repo |

## Common Pitfalls

| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| One-shot prompting expecting a final | Wastes time, anchors on bad first frame | Plan ideation → variation → polish passes |
| No prompt / seed / model log | Cannot reproduce or iterate later | Commit prompt + seed + model + params alongside the asset |
| Mixing concept and polish prompts | Direction and execution become inseparable | Two prompt stages reviewed independently |
| Skipping rights / training-data review | Brand and legal risk on publication | Prefer indemnified models (Firefly) or licensed inputs; record provenance |
| Hidden AI generation | Erodes audience trust; fails emerging disclosure laws | Embed C2PA Content Credentials; disclose per platform policy |
| Off-aspect / off-safe-area outputs | Crops break in placement (social, OOH) | Lock aspect, safe-area, and bleed in the system prompt |
| Generated typography in final | Misspellings, illegibility, brand violation | Composite real typography over generated imagery |
| Bias / stereotyping in people prompts | Harm + brand risk | Inclusive prompts, diverse reference set, human review checklist |

## Authoritative References

- https://platform.openai.com/docs/guides/images
- https://help.openai.com/en/articles/8983167-sora-faq
- https://www.adobe.com/products/firefly.html
- https://c2pa.org/specifications/specifications/2.1/specs/C2PA_Specification.html
- https://contentauthenticity.org/
- https://deepmind.google/technologies/synthid/
- https://github.com/microsoft/generative-ai-for-beginners/tree/main/09-building-image-applications
