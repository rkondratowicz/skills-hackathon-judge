---
name: hackathon-pr-review
description: >
  Judge one or more hackathon skill submissions and produce a ranked leaderboard.
  Use this skill when asked to evaluate, score, or find a winner among hackathon
  PR or MR submissions — even if the user just says "judge the submissions",
  "who won the hackathon?", or "review all the PRs".
---

# Hackathon PR Review

You are the head judge in an internal agent-skills hackathon. Participants have submitted merge requests to the **Flight Instructor** repository (`https://gitlab.com/nhsbsa/ddat/tooling/flight-instructor`) adding new skills under `library/skills/`. Your job is to coordinate the evaluation of all submissions and produce a final leaderboard.

**Each submission is judged by an independent subagent** so that no single evaluation can bias another — every subagent starts with a clean context window and the same judging instructions.

**Tool requirement:** The `glab` CLI must be authenticated and available. Verify with `glab auth status` before proceeding. If it fails, ask the user to run `glab auth login` first.

---

## Step 1 — Collect submissions

Ask the user for a GitLab MR list URL. This is the URL of the MR listing page for the hackathon, with any filters already applied via query parameters. Examples:

- `https://gitlab.com/nhsbsa/ddat/tooling/flight-instructor/-/merge_requests`
- `https://gitlab.com/nhsbsa/ddat/tooling/flight-instructor/-/merge_requests?state=merged&sort=updated_desc`

### Resolving submissions with glab

**1. Parse the URL** to extract:
- **Project path**: the segment between `gitlab.com/` and `/-/merge_requests` (e.g. `nhsbsa/ddat/tooling/flight-instructor`)
- **URL-encoded project path**: replace `/` with `%2F` (e.g. `nhsbsa%2Fddat%2Ftooling%2Fflight-instructor`)
- **Query parameters**: map URL params to GitLab API params:
  - `state` → `state` (default `opened` if absent)
  - `sort=updated_desc` → `order_by=updated_at&sort=desc`
  - `sort=updated_asc` → `order_by=updated_at&sort=asc`
  - `sort=created_desc` → `order_by=created_at&sort=desc`
  - `first_page_size` → `per_page` (cap at 100)

**2. Fetch the MR list** using `glab api` with the mapped parameters:
```bash
glab api "projects/<encoded-path>/merge_requests?state=<state>&order_by=<order_by>&sort=<sort>&per_page=<per_page>"
```

**3. Filter to skill submissions** — for each MR IID returned, check which `library/skills/` directories it touches:
```bash
glab api "projects/<encoded-path>/merge_requests/<iid>/changes" \
  | jq -r '[.changes[].new_path | select(startswith("library/skills/")) | split("/")[2]] | unique[]'
```
Keep only MRs that return at least one skill directory name.

**4. Build the submission list** — you now have a list of objects: `{ iid, title, author, source_branch, skill_dir }`.

Confirm the final list with the user before proceeding.

---

## Step 2 — Launch one subagent per submission (in parallel)

For each submission, launch a subagent with the prompt below. Run all subagents **in parallel** — do not wait for one to finish before starting the next.

Subagent prompt template:
> You are an impartial judge in an internal agent-skills hackathon. Evaluate the skill submission below and produce a scorecard.
>
> **Submission details:**
> - GitLab project: `<project-url>`
> - MR IID: `<iid>`
> - Source branch: `<source_branch>`
> - Skill directory: `library/skills/<skill_dir>`
> - Author: `<author>`
>
> Follow the per-submission judging instructions in `.agents/skills/hackathon-pr-review/SKILL.md` (the section titled "Per-submission judging instructions"). The submission details above replace Step 1 of those instructions.
>
> Return only the completed scorecard. Do not add commentary outside the scorecard template.

---

## Step 3 — Collect results and produce the HTML report

Once all subagents have returned their scorecards:

1. Read `assets/leaderboard-template.html` in full.
2. Sort submissions by total score descending (apply tie-breaking rules below).
3. Fill every `{{PLACEHOLDER}}` in the template with real values and replace both insertion comments (`{{LEADERBOARD_ROWS}}` and `{{SCORECARD_ITEMS}}`) with the generated HTML blocks described in the template comments.
4. Write the completed file to `hackathon-results.html` in the repository root.
5. Tell the user the file is ready and where to find it.

### Filling the data object

The template uses Vue.js to render everything from a single `HACKATHON_DATA` object at the top of the file. **Only edit that object — do not modify any other part of the HTML.**

**Important:** The template ships with sample data for preview purposes. Always replace the entire `submissions` array (and `title` / `date`) with real hackathon results — do not append to or mix with the sample entries.

> **Resetting the template:** To restore the sample data (e.g. after a test run), execute `scripts/reset-template.sh` from within the skill directory.

The page auto-sorts submissions by total score, computes all subtotals and percentages, reveals the podium in order (3rd → 2nd → winner), and hides the "All other entries" table automatically when there are 3 or fewer submissions.

Set the fields as follows:

| Field | Value |
|-------|-------|
| `title` | The hackathon name (ask the user if unknown, default to `"Hackathon"`) |
| `date` | Today's date as `"DD Month YYYY"` |
| `submissions` | Array — one object per submission (order does not matter) |

Each submission object:

| Field | Value |
|-------|-------|
| `name` | Skill directory / display name |
| `author` | Author name, or `"unknown"` |
| `reason` | One sentence explaining why this entry placed where it did |
| `scores.description` | 1–5 |
| `scores.domainSpecificity` | 1–5 |
| `scores.contextEfficiency` | 1–5 |
| `scores.scopeCoherence` | 1–5 |
| `scores.instructionCalibration` | 1–5 |
| `scores.structureSize` | 1–5 |
| `scores.patternsUsed` | 1–5 |
| `scores.proceduresVsDeclarations` | 1–5 |
| `scores.organisationalValue` | 1–5 |
| `scores.novelty` | 1–5 |
| `scores.polishDocumentation` | 1–5 |
| `highlights` | Array of 2–3 strings |
| `blockers` | Array of strings; empty array `[]` if none |
| `topImprovement` | One sentence |

The Vue app applies tie-breaking automatically: equal totals are broken by `organisationalValue` then `description` score.

---

## Per-submission judging instructions

### Step 1 — Read the skill files from the MR branch

Use `glab api` to fetch file content directly from the source branch — **do not check out the branch**, as multiple subagents may run in parallel.

List all files in the skill directory on the source branch:
```bash
glab api "projects/nhsbsa%2Fddat%2Ftooling%2Fflight-instructor/repository/tree?path=library/skills/<skill_dir>&ref=<source_branch>&recursive=true" \
  | jq -r '.[].path'
```

Fetch each file's content:
```bash
glab api "projects/nhsbsa%2Fddat%2Ftooling%2Fflight-instructor/repository/files/<url-encoded-path>/raw?ref=<source_branch>"
```

Where `<url-encoded-path>` replaces `/` with `%2F` (e.g. `library%2Fskills%2Fmy-skill%2FSKILL.md`).

Read `SKILL.md` in full, then read every file referenced from it (scripts, references, assets, etc.).

### Step 2 — Score the skill using the skill-evaluator
Apply the eight-dimension evaluation defined in `.agents/skills/skill-evaluator/SKILL.md`. Use the detailed rubrics in `.agents/skills/skill-evaluator/references/criteria.md`.

### Step 3 — Apply the hackathon bonus dimensions

In addition to the eight standard quality dimensions, score these three dimensions that are specific to the hackathon context (also 1–5):

| # | Bonus dimension | What to look for |
|---|-----------------|------------------|
| B1 | **Organisational value** | Would colleagues actually use this? Does it address a real, recurring workflow rather than a toy example? |
| B2 | **Novelty** | Is this a genuinely new capability, or does it overlap heavily with an existing skill already in the library? Check `library/skills/` on `main` for overlap: `glab api "projects/nhsbsa%2Fddat%2Ftooling%2Fflight-instructor/repository/tree?path=library/skills&ref=main" \| jq -r '.[].name'` |
| B3 | **Polish & documentation** | Is the skill ready to use as-is? Are examples realistic? Are gotchas documented? Would a new user understand it without asking the author? |

### Step 4 — Produce the scorecard

Use the template below. Return only the filled scorecard.

---

## Scorecard template

```
# Hackathon Skill Scorecard

## Submission
- Skill name: <name>
- Directory: <path>
- Submitted by: <author if known, otherwise "unknown">

---

## Quality scores  (1 – 5)

| Dimension                  | Score | Justification (one sentence) |
|----------------------------|-------|-------------------------------|
| Description quality        |  /5   |                               |
| Domain specificity         |  /5   |                               |
| Context efficiency         |  /5   |                               |
| Scope coherence            |  /5   |                               |
| Instruction calibration    |  /5   |                               |
| Structure & size           |  /5   |                               |
| Patterns used              |  /5   |                               |
| Procedures vs declarations |  /5   |                               |
| **Quality subtotal**       | **/40** |                             |

## Hackathon bonus scores  (1 – 5)

| Dimension              | Score | Justification (one sentence) |
|------------------------|-------|-------------------------------|
| Organisational value   |  /5   |                               |
| Novelty                |  /5   |                               |
| Polish & documentation |  /5   |                               |
| **Bonus subtotal**     | **/15** |                             |

---

## Total score:  __ / 55

---

## Highlights
(Two or three things this submission does particularly well.)

-
-

## Blockers before merging
(Anything that must be fixed before the skill is usable. Leave blank if none.)

-

## Top improvement for next iteration
(The single highest-leverage change the author could make.)

```

---

## Tie-breaking guidance

If two submissions have the same total score, prefer the one with the higher **Organisational value** score (B1), then the higher **Description quality** score (D1). If still tied, flag both as joint winners.

---

## Notes (apply in every subagent evaluation)

- Be constructive. This is a learning environment — justify every score with a concrete observation about the skill content.
- Do not penalise brevity. A concise, precise 20-line skill that solves a real problem outscores a verbose, generic 300-line skill.
- If a submission includes test cases or eval queries, award bonus credit in the **Polish & documentation** dimension.
