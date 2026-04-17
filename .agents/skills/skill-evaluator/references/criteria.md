# Skill Evaluation Criteria

Detailed rubrics for each scoring dimension. Load this file when you need the
full rubric detail beyond what is summarised in `SKILL.md`.

---

## Dimension 1 — Description quality

The `description` field is the sole mechanism agents use to decide whether to
load a skill. It must trigger reliably on relevant prompts and not trigger on
unrelated ones.

### Checklist
- [ ] Opens with imperative phrasing ("Use this skill when…")
- [ ] Describes user intent, not implementation mechanics
- [ ] Lists multiple contexts including indirect ones (user doesn't name the
      domain explicitly)
- [ ] Includes at least one near-miss exclusion or boundary clarification
- [ ] Under 1 024 characters (hard limit)
- [ ] Covers both simple single-step and complex multi-step variants of the task

### Common failures
| Symptom | Root cause |
|---------|-----------|
| Skill never triggers | Description too narrow or written as declarative rather than imperative |
| Skill triggers on unrelated tasks | Description too broad; missing boundary/exclusion language |
| Skill triggers inconsistently | Description matches the task but relies on exact keyword match rather than intent |

---

## Dimension 2 — Domain specificity

Skills add value by supplying context the agent cannot derive from general
training. A skill that only restates things the LLM already knows costs context
budget without adding capability.

### Evidence of high specificity (positive signals)
- Named internal tools, libraries, or APIs with non-obvious usage patterns
- Schema details, field names, or data conventions specific to a project
- Failure modes and their resolutions discovered through real use
- Gotchas that contradict reasonable default assumptions
- Procedures reverse-engineered from incident reports, runbooks, or version
  control history

### Evidence of low specificity (negative signals)
- "Follow best practices for…"
- "Handle errors appropriately"
- "Make sure to validate inputs"
- Explanations of widely-known concepts (what REST is, how SQL works)

---

## Dimension 3 — Context efficiency

Every token in `SKILL.md` competes for the agent's attention with conversation
history, system context, and other active skills. Unnecessary content degrades
performance.

### Test for each sentence
> "Would the agent get this wrong without this instruction?"

If the answer is "no" or "probably not", the sentence is a candidate for
removal.

### Progressive disclosure
Content that is only needed in certain situations should live in `references/`
or `assets/` with an explicit load trigger, not in `SKILL.md`. Examples:
- Full API error reference → load only when a non-200 response is received
- Large output template → load only when producing final output
- Detailed schema → load only when constructing queries

---

## Dimension 4 — Scope coherence

### Signs of correct scope
- The skill can be described in one sentence of the form "do X for Y"
- It can be loaded alongside 5–10 other skills without risking instruction
  conflicts
- Removing any major section would leave the task incomplete

### Signs of over-scoping
- The description requires "and" to cover what the skill does at the top level
- It contains two or more distinct workflows that have separate trigger
  conditions
- Sections of the skill are only relevant for a minority of use cases and could
  be a separate skill

### Signs of under-scoping
- The entire skill is a single instruction that the agent would follow anyway
- The skill describes a single tool call with no surrounding workflow

---

## Dimension 5 — Instruction calibration

### When to be prescriptive
- Operations that are fragile or irreversible (database migrations, file
  overwrites)
- Steps that must happen in a specific order
- Situations where consistency matters across runs (output format, naming
  conventions)
- Tool flags or commands where the wrong option causes silent errors

### When to be flexible
- Steps where multiple valid approaches exist and the choice doesn't affect the
  outcome
- Creative or subjective parts of the task
- Situations where the agent's judgment is likely to be as good as any specific
  instruction

### Defaults over menus
> "Use pdfplumber for text extraction. For scanned PDFs requiring OCR, use
> pdf2image with pytesseract instead."

Not:
> "You can use pypdf, pdfplumber, PyMuPDF, or pdf2image depending on your
> needs."

---

## Dimension 6 — Structure & size

### Size targets
| Metric | Target |
|--------|--------|
| SKILL.md lines | < 500 |
| SKILL.md tokens | < 5 000 |
| Description characters | < 1 024 |

### Structure signals
- Top-level headers orient the agent without reading every section
- Sections follow a logical execution order (orientation → steps → gotchas →
  output format)
- Code blocks used for commands, templates, and examples
- References to external files include an explicit load trigger condition

---

## Dimension 7 — Patterns used

### Gotchas section
High value when the domain has environment-specific facts that defy reasonable
assumptions. Must contain *specific* gotchas, not generic advice.

Good gotcha:
> The `users` table uses soft deletes. Queries must include
> `WHERE deleted_at IS NULL` or results will include deactivated accounts.

Bad "gotcha" (generic advice, does not count):
> Always validate user input before processing.

### Output templates
Appropriate when the skill must produce output in a format that is non-trivial
to describe in prose (structured reports, specific JSON shapes, regulated
document formats). Provide a concrete fill-in template, not a prose description.

### Checklists
Appropriate for multi-step workflows where steps have dependencies or the agent
might skip a step. The checklist lets the agent track progress.

### Validation loops
Appropriate when the skill produces output that can be mechanically verified.
Pattern: do work → run validator → fix → repeat.

### Plan-validate-execute
Appropriate for batch or destructive operations. Pattern: produce intermediate
plan in structured format → validate plan against source of truth → execute only
after validation passes.

---

## Dimension 8 — Procedures vs declarations

### Procedural (good)
Describes a method that generalises across instances:
> 1. Read the schema from `references/schema.yaml` to find relevant tables
> 2. Join tables using the `_id` foreign key convention
> 3. Apply filters from the user's request as WHERE clauses
> 4. Aggregate and format as a markdown table

### Declarative (bad)
Describes a specific answer or vague outcome:
> Join the `orders` table to `customers` on `customer_id`, filter where
> `region = 'EMEA'`, and sum the `amount` column.

Or:
> Produce high-quality, well-structured output that meets the user's needs.

Declarations are only acceptable for fixed constraints (output format
invariants, security rules, naming conventions) that genuinely should not vary
across instances.
