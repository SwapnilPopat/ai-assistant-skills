---
name: data-visualization
description: Design and specify charts that pick the right encoding for the question, use perceptually correct color ramps, are accessible (CVD, screen reader, keyboard), and degrade well at small sizes.
source: https://vega.github.io/vega-lite/
---
# Data Visualization
Good charts answer one question with the highest-fidelity visual encoding the data allows, and stay legible across devices, color-vision types, and assistive tech.

## When to Use
- Picking a chart type for a specific analytical question.
- Designing dashboards, reports, or in-app analytics.
- Auditing existing charts for misleading scales, weak encodings, or CVD failures.
- Specifying a viz layer for engineering (Vega-Lite, D3, Plot, ECharts, Recharts).
- Adding screen-reader/keyboard support to interactive charts.

## Stack Baseline (2026)
| Concern | Choice |
|---|---|
| Spec / engine | Vega-Lite (declarative), Observable Plot, D3 (custom), ECharts (perf) |
| Color ramps | Viridis/Magma/Cividis (sequential), BrBG/RdBu (diverging), Okabe-Ito/Tableau 10 (categorical) |
| Accessibility | WCAG 2.2, ARIA `role="img"` + `aria-label`/`<desc>`, keyboard tooltips, `<table>` fallback |
| CVD | Sim Daltonism / Stark; never red-green alone |
| Color authoring | OKLCH ramps for perceptual steps |
| Annotation | Direct labels on series; reference lines; `<title>` and `<desc>` in SVG |
| Responsive | Container queries; simplified mobile variants; small multiples |

## Prerequisites
- A clear analytical question per chart ("is X growing faster than Y?").
- Real data sample, including edge cases (zeros, negatives, missing).
- Tokens for typography, color, and spacing from the design system.

## Instructions
1. **Start from the question, not the chart.** Map question type → encoding: comparison → bar; trend → line/area; part-of-whole → stacked bar (rarely pie); distribution → histogram/box/violin; correlation → scatter/heatmap; flow → Sankey.
2. **Honor the encoding hierarchy** (Cleveland-McGill): position > length > angle > area > color hue > saturation. Encode the most important variable in the most accurate channel.
3. **Pick a scale honestly.** Bar charts must start at zero; line charts may not. Use log scales only for multiplicative data and label the scale clearly.
4. **Choose the right color ramp**: sequential for ordered magnitudes, diverging for signed deviation around a meaningful midpoint, categorical (≤8) for unordered groups. Reserve red/green for true semantics; never as the sole categorical pair.
5. **Add redundancy**: shape + color for series, direct labels over legends when ≤5 series, patterns/dasharrays for line groups, text annotations for the takeaway.
6. **Show uncertainty** when present: error bars, confidence bands, IQR boxes. Hiding it is a lie.
7. **Make it accessible**: SVG `role="img"` with `aria-label` summary and `<desc>` longer description; provide a data table fallback; keyboard-focusable points with tooltip on focus; respect `prefers-reduced-motion` for transitions.
8. **Design for small sizes** with container queries: drop minor gridlines, rotate or abbreviate axis labels, switch to sparklines or summary KPIs below a threshold.
9. **Annotate the insight.** A chart without a takeaway is a lookup table.

```json
// Vega-Lite: monthly revenue with target reference line and direct labels
{
  "$schema": "https://vega.github.io/schema/vega-lite/v5.json",
  "data": {"name": "revenue"},
  "layer": [
    {"mark": {"type": "line", "point": true},
     "encoding": {
       "x": {"field": "month", "type": "temporal", "axis": {"format": "%b"}},
       "y": {"field": "revenue", "type": "quantitative", "axis": {"title": "Revenue (USD)"}},
       "color": {"field": "region", "scale": {"range": ["#0072B2","#E69F00","#009E73"]}},
       "strokeDash": {"field": "region"}
     }},
    {"mark": "rule", "encoding": {"y": {"datum": 50000}, "color": {"value": "#888"}}}
  ]
}
```

```css
.chart { container-type: inline-size; }
@container (max-width: 480px) {
  .chart .gridline-minor, .chart .legend { display: none; }
  .chart .axis-label { font-size: .75rem; }
}
```

**Do**: pick chart by question, label directly, encode in position when possible, supply table fallback.
**Don't**: use 3D, dual y-axes, pie charts with >5 slices, rainbow ramps, or red/green as sole encoding.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Truncated y-axis on bars | Inflates apparent differences | Start bar y-axis at zero |
| Rainbow (jet) ramp | Not perceptually uniform; CVD-hostile | Use Viridis/Magma/Cividis |
| Pie with many slices | Angles are hard to compare | Stacked/sorted bar or treemap |
| Color-only series identity | Fails for CVD and B&W print | Add shape, dasharray, or label |
| Dual y-axes | Implies false correlation | Small multiples or indexed lines |
| Legend far from data | High eye-travel cost | Direct labels at line ends |
| No alt text or table | Inaccessible to AT users | `aria-label` + `<desc>` + table fallback |
| Animations on load | Distracts from comparison | Animate only on interaction; honor reduced-motion |

## Output Format
Deliver per chart: (1) the question it answers, (2) chart type rationale, (3) Vega-Lite/D3 spec or Figma frame, (4) color ramp + CVD check, (5) accessibility annotations (label, description, table fallback), (6) responsive breakpoints/container rules, (7) annotation/insight copy.

## Authoritative References
- Vega-Lite — https://vega.github.io/vega-lite/
- Observable Plot — https://observablehq.com/plot/
- Tableau viz reference — https://www.tableau.com/learn/articles/data-visualization
- ColorBrewer 2 — https://colorbrewer2.org/
- Okabe-Ito CVD palette — https://jfly.uni-koeln.de/color/
- W3C WAI Complex Images — https://www.w3.org/WAI/tutorials/images/complex/
- Cleveland & McGill encoding study — https://www.cs.ubc.ca/~tmm/courses/cpsc533c-04-spr/readings/cleveland.pdf
