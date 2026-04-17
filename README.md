# Agent Skills Hackathon Judge

This repository is set up to run an automated judging agent for the [Flight Instructor](https://gitlab.com/nhsbsa/ddat/tooling/flight-instructor) agent-skills hackathon. It evaluates skill submissions from GitLab merge requests and produces a scored, ranked leaderboard.

## How it works

Judging is handled by the **`hackathon-pr-review`** skill. When invoked, the agent:

1. Fetches all MRs from the provided GitLab URL and filters to those that add skills under `library/skills/`.
2. Launches one independent subagent per submission (in parallel) to evaluate each skill impartially.
3. Scores each submission across **11 dimensions** — 8 standard quality criteria plus 3 hackathon-specific bonus criteria (organisational value, novelty, polish & documentation).
4. Compiles all scorecards and writes a finished leaderboard to `hackathon-results.html`.

## Prerequisites

The [`glab`](https://gitlab.com/gitlab-org/cli) CLI must be installed and authenticated:

```bash
glab auth status   # should show "Logged in"
glab auth login    # run this first if not already authenticated
```

## Usage

Open GitHub Copilot Chat (agent mode) and invoke the skill by describing the task. Paste the GitLab MR listing URL — with any filters you want already applied as query parameters:

> Judge the hackathon submissions at `https://gitlab.com/nhsbsa/ddat/tooling/flight-instructor/-/merge_requests?state=merged`

The agent will confirm the list of submissions with you before scoring begins.

### URL filters

| Goal | Example query parameter |
|------|------------------------|
| Only merged MRs | `state=merged` |
| Most recently updated first | `sort=updated_desc` |
| Limit results | `first_page_size=20` |

## Output

The agent writes `hackathon-results.html` to the repository root. Open it in a browser to see:

- **Podium** — top 3 revealed in reverse order
- **Full leaderboard** — all entries ranked by total score
- **Per-entry scorecards** — scores, highlights, blockers, and top improvement suggestion for every submission

## Scoring criteria

| # | Dimension | Max |
|---|-----------|-----|
| 1 | Description quality | 5 |
| 2 | Domain specificity | 5 |
| 3 | Context efficiency | 5 |
| 4 | Scope coherence | 5 |
| 5 | Instruction calibration | 5 |
| 6 | Structure & size | 5 |
| 7 | Patterns used | 5 |
| 8 | Procedures vs declarations | 5 |
| B1 | Organisational value *(bonus)* | 5 |
| B2 | Novelty *(bonus)* | 5 |
| B3 | Polish & documentation *(bonus)* | 5 |
| | **Total** | **55** |

Ties are broken first by organisational value (B1), then by description quality (1).

## Repository structure

```
.agents/skills/
  hackathon-pr-review/   # main judging skill
    SKILL.md             # skill instructions
    assets/              # leaderboard HTML template
    scripts/             # helper scripts (e.g. reset-template.sh)
  skill-evaluator/       # quality rubric used by each subagent
    SKILL.md
    references/          # detailed scoring criteria
skills-lock.json         # pinned skill versions
```
