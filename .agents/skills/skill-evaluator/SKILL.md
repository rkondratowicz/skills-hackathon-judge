---
name: skill-evaluator
description: >
  Evaluate the quality of an agent skill — review its SKILL.md and supporting
  files against authoring best practices, score each dimension, and produce a
  prioritised list of concrete improvements. Use this skill when the user wants
  to audit, grade, or get feedback on a skill they have written or are
  considering merging. Triggers even if the user just says "review my skill",
  "is this skill well written?", or "what's wrong with this skill?", without
  explicitly mentioning evaluation or best practices.
---

# Skill Evaluator

Evaluate an existing skill against the authoring best practices documented at
agentskills.io and produce a structured quality report with an overall score and
prioritised, actionable recommendations.

---

## Step 1 — Locate the skill

If the user has not supplied a path, ask for the path to the skill directory (or
the `SKILL.md` file directly). Once located:

1. Read `SKILL.md` in full.
2. List the directory to discover any supporting files (`references/`,
   `assets/`, `scripts/`, etc.) and read any that are referenced from
   `SKILL.md`.

---

## Step 2 — Score each dimension

Evaluate the skill across the eight dimensions below. For each dimension assign
a score of **1 – 5** and note specific evidence from the skill that justifies
the score. Use the scoring rubrics in `references/criteria.md`.

| # | Dimension |
|---|-----------|
| 1 | **Description quality** — triggers reliably on the right prompts |
| 2 | **Domain specificity** — grounded in real expertise, not generic advice |
| 3 | **Context efficiency** — adds only what the agent lacks; omits what it already knows |
| 4 | **Scope coherence** — encapsulates one coherent unit of work |
| 5 | **Instruction calibration** — prescriptive where fragile, flexible where valid; picks defaults over menus |
| 6 | **Structure & size** — well-organised; core instructions under ~500 lines / 5 000 tokens; progressive disclosure used where content is large |
| 7 | **Patterns used** — appropriate use of gotchas, output templates, checklists, validation loops |
| 8 | **Procedures vs declarations** — teaches a reusable approach rather than answering one specific instance |

---

## Step 3 — Produce the quality report

Output the report using the template below. Fill every section; do not omit
sections that score well.

```
# Skill Quality Report — <skill name>

## Overall score
<weighted average of the eight dimension scores, rounded to one decimal>  /  5

## Dimension scores

| Dimension                  | Score | Summary |
|----------------------------|-------|---------|
| Description quality        |  x/5  | …       |
| Domain specificity         |  x/5  | …       |
| Context efficiency         |  x/5  | …       |
| Scope coherence            |  x/5  | …       |
| Instruction calibration    |  x/5  | …       |
| Structure & size           |  x/5  | …       |
| Patterns used              |  x/5  | …       |
| Procedures vs declarations |  x/5  | …       |

## Strengths
- <concrete strength with reference to specific content in the skill>
- …

## Prioritised improvements

### P1 — Critical (score ≤ 2 on any dimension, or blocks reliable triggering)
1. <specific problem> → <specific fix>
   …

### P2 — Important (score 3 on any dimension, or notable wasted context)
1. <specific problem> → <specific fix>
   …

### P3 — Minor (polish, style, optional patterns that would add value)
1. <specific problem> → <specific fix>
   …

## Description eval queries
Generate 6 eval queries (3 should-trigger, 3 should-not-trigger near-misses)
the skill author can use to test description triggering manually.

Should trigger:
- "<query>"
- "<query>"
- "<query>"

Should NOT trigger (near-misses):
- "<query>"
- "<query>"
- "<query>"
```

---

## Scoring guidance

### Overall score weighting

Weight the dimensions as follows when computing the overall score:

| Dimension                  | Weight |
|----------------------------|--------|
| Description quality        | 20 %   |
| Domain specificity         | 15 %   |
| Context efficiency         | 15 %   |
| Scope coherence            | 10 %   |
| Instruction calibration    | 15 %   |
| Structure & size           | 10 %   |
| Patterns used              | 10 %   |
| Procedures vs declarations | 5 %    |

### What a good description looks like

A strong description (score 4–5):
- Opens with imperative phrasing: "Use this skill when…" rather than "This skill
  does…"
- Describes what the **user is trying to achieve**, not the skill's internal
  mechanics
- Explicitly lists contexts where the skill applies, including cases where the
  user does not name the domain directly
- Distinguishes the skill from adjacent capabilities (near-miss exclusions)
- Is under 1 024 characters

A weak description (score 1–2):
- Written in third-person declarative form ("This skill processes CSV files")
- Describes implementation, not user intent
- So broad it would trigger on unrelated tasks, or so narrow it misses obvious
  use cases
- Exceeds 1 024 characters

### What domain specificity looks like

Score 4–5: Contains project-specific conventions, non-obvious edge cases,
concrete tool/API names, schema details, or failure modes an LLM would not know
from its training data alone.

Score 1–2: Contains only generic advice ("handle errors appropriately", "follow
best practices") that adds nothing beyond the agent's baseline capability.

### Context efficiency

Score 4–5: Every sentence answers "Would the agent get this wrong without this
instruction?" No content explains concepts the agent already knows (what a PDF
is, how HTTP works, what a database migration does).

Score 1–2: Significant portions explain things the agent already knows, or
include reference material that is never needed on every run but is not deferred
to a `references/` file.

### Scope coherence

Score 4–5: Covers exactly one coherent unit of work. Could be loaded alongside
other skills without risking conflicting instructions.

Score 1–2: Either too narrow (a single trivial step that doesn't need a skill)
or too broad (combines multiple distinct workflows that should be separate
skills).

### Instruction calibration

Score 4–5: Prescriptive for fragile, order-sensitive, or consistency-critical
operations. Flexible (or explains *why*) where multiple approaches are valid.
When multiple tools could work, picks a default and mentions alternatives briefly
rather than presenting them as equal options.

Score 1–2: Either uniformly prescriptive (micromanages steps the agent can
handle) or uniformly vague ("use the best approach"), or presents a menu of
equal options without a recommended default.

### Structure & size

Score 4–5: `SKILL.md` is under ~500 lines / 5 000 tokens. Detailed reference
material is in `references/` with explicit load triggers ("Read
`references/api-errors.md` if the API returns a non-200 status code"). Sections
use headers that allow the agent to orient quickly.

Score 1–2: `SKILL.md` exceeds 500 lines with content that could be deferred, or
the file is structurally flat and hard to navigate.

### Patterns used

Award points for each pattern that is appropriate for the skill type and
correctly implemented:

- **Gotchas section** — environment-specific facts that defy reasonable
  assumptions (not generic advice)
- **Output template** — a concrete template for a specific required output
  format
- **Checklist** — for multi-step workflows with dependencies or validation gates
- **Validation loop** — do work → run validator → fix → repeat until passes
- **Plan-validate-execute** — for batch or destructive operations

Score 4–5: All patterns appropriate to the skill type are present and correctly
implemented.
Score 1–2: Patterns that would directly reduce agent errors are absent, or
patterns are present but badly implemented (e.g., a "gotchas" section that
contains only generic advice).

### Procedures vs declarations

Score 4–5: Instructions describe a reusable approach that generalises across
instances of the task. Specific details (output format constraints, tool flags,
field names) are included where necessary, but the *method* generalises.

Score 1–2: Instructions answer a specific instance of the task rather than
teaching a method, or are entirely declarative ("produce high-quality output")
with no procedural guidance.

---

## Gotchas

- A description that scores 1–2 almost always blocks the skill from providing
  value regardless of how good the body is. Flag this as P1.
- "Gotchas" sections filled with generic advice ("always validate user input")
  score 1 for the Patterns dimension, same as having no gotchas section at all.
- A skill that the agent can complete perfectly well without is a strong signal
  the skill adds no value. Note this explicitly in the report if evident.
- Do not penalise brevity. A 20-line skill that scores 5/5 on domain specificity
  is better than a 400-line skill full of content the agent already knows.
