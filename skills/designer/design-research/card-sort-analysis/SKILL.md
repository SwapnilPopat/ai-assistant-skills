---
name: card-sort-analysis
description: Analyze open, closed, or hybrid card sort results to inform IA and navigation. Use to derive categories, similarity matrices, and dendrograms grounded in real user mental models.
source: NN/g, Optimal Workshop, Donna Spencer
---

# Card Sort Analysis

Turn card sort data into evidence-based information architecture decisions.

## When to Use
- Defining or restructuring navigation, taxonomy, or content hubs.
- Validating proposed categories before committing to a tree test or build.
- Diagnosing findability issues surfaced by analytics or support tickets.
- **When NOT to use**: when the real problem is label wording (use first-click testing) or when the content set is undefined — do a content inventory first.

## Stack Baseline (2026)
| Need | Tool / Standard |
|---|---|
| Run study | Optimal Workshop (OptimalSort), UserZoom, Maze |
| Recruit | Lyssna, UserTesting, Ethnio |
| Stats | Built-in similarity matrix, dendrogram (Ward's linkage), best-merge method |
| Validation | Treejack, Lyssna tree test |
| Method reference | NN/g card sorting articles, Donna Spencer *Card Sorting* |
| Compliance | GDPR consent + pseudonymization of participant data |

## Prerequisites
- Stable card set (30-60 cards typical); pilot with 3 users to catch confusing labels first.
- Decided sort type: **open** (discover model), **closed** (validate categories), **hybrid** (discover + validate, slightly higher cognitive load).
- Sample size: n=15-30 per segment for a stable similarity matrix. <15 = directional only.

## Instructions
1. **Clean the dataset**: drop incomplete sorts (<70% cards placed); flag satisficing (all cards in one bucket, identical category names across sorts).
2. **Normalize labels**: lemmatize participant category names before counting (`Account`, `Accounts`, `My account` → one canonical label).
3. **Build the similarity matrix**: % of pairs co-occurring in the same group across participants. Pairs ≥60% are strong; ≥80% are near-certain.
4. **Cluster**: run hierarchical clustering (Ward's linkage or actual agreement method); inspect the dendrogram and cut at the level that yields 5-9 top categories.
5. **Compare to current IA**: overlay user clusters on the existing nav; flag mismatches, orphan cards, and items that belong in two places.
6. **Name categories**: prefer participant-generated labels weighted by frequency and clarity; eliminate internal jargon.
7. **Flag ambiguous cards**: cards split ~40/40 across two clusters need rewording, splitting, or duplication via cross-linking.
8. **Validate**: convert the proposed IA into a tree test (Treejack/Lyssna). Target ≥70% direct success on primary tasks before shipping.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| n<10 with open sort | Similarity matrix is mostly noise | Recruit to ≥15 per segment |
| Mixing user types | Averages away mental-model differences | Analyze per segment, then compare overlays |
| Naming from one verbose participant | Adopts outlier vocabulary | Weight by frequency + clarity test |
| Skipping tree testing | Card sort proves grouping, not findability | Always validate the resulting IA |
| Ignoring "I don't know" cards | Hides comprehension problems with the content itself | Rewrite or remove the card |
| Forcing 5 top categories by reflex | Distorts the user's mental model | Let the dendrogram speak |

## Output Format
- Similarity matrix heatmap, dendrogram image, and proposed category tree.
- Per-card disposition table: confident / ambiguous / reword / drop.
- Recommended IA + tree test plan with task list and success criteria.
- Per-segment overlay if multiple user types were sorted.

## Authoritative References
- https://www.nngroup.com/articles/card-sorting-definition/
- https://www.nngroup.com/articles/analyze-card-sort-data/
- https://www.optimalworkshop.com/learn/101s/card-sorting/
- https://rosenfeldmedia.com/books/card-sorting/
- https://www.iso.org/standard/77520.html
