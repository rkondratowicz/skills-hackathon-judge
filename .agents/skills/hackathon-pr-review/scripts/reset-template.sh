#!/usr/bin/env bash
# reset-template.sh
# Resets the HACKATHON_DATA object in assets/leaderboard-template.html back to
# the original sample data so the template renders correctly as a preview.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE="$SCRIPT_DIR/../assets/leaderboard-template.html"

if [[ ! -f "$TEMPLATE" ]]; then
  echo "Error: template not found at $TEMPLATE" >&2
  exit 1
fi

python3 - "$TEMPLATE" <<'PYEOF'
import sys, re

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    content = f.read()

SAMPLE_BLOCK = """\
<script>
const HACKATHON_DATA = {
  title: "Spring Hackathon",
  date: "17 April 2026",
  submissions: [
    {
      name: "csv-analyser",
      author: "alice",
      reason: "Combines domain-specific schema knowledge with a tight, well-tested workflow that addresses a genuine recurring pain point across the analytics team.",
      scores: {
        description:              5,
        domainSpecificity:        5,
        contextEfficiency:        4,
        scopeCoherence:           5,
        instructionCalibration:   4,
        structureSize:            4,
        patternsUsed:             4,
        proceduresVsDeclarations: 4,
        organisationalValue:      5,
        novelty:                  4,
        polishDocumentation:      5,
      },
      highlights: [
        "Gotchas section captures three non-obvious edge cases that would otherwise cause silent data loss.",
        "Output template ensures consistent markdown tables across all runs.",
        "Includes a working validation script bundled in scripts/.",
      ],
      blockers: [],
      topImprovement: "Add a plan-validate-execute pattern for destructive column overwrites to prevent accidental data mutation.",
    },
    {
      name: "pr-summariser",
      author: "bob",
      reason: "Clear, well-scoped description and strong domain specificity, held back slightly by verbose context that repeats what the agent already knows about GitHub.",
      scores: {
        description:              4,
        domainSpecificity:        4,
        contextEfficiency:        3,
        scopeCoherence:           4,
        instructionCalibration:   4,
        structureSize:            4,
        patternsUsed:             3,
        proceduresVsDeclarations: 4,
        organisationalValue:      4,
        novelty:                  4,
        polishDocumentation:      4,
      },
      highlights: [
        "Description correctly uses imperative phrasing and lists indirect trigger contexts.",
        "Provides a concrete output template for PR summaries that teams can drop into Confluence.",
      ],
      blockers: [],
      topImprovement: "Remove the two paragraphs explaining how pull requests work — the agent already knows this and they dilute the domain-specific content.",
    },
    {
      name: "db-migration-runner",
      author: "carol",
      reason: "Solid plan-validate-execute pattern and good gotchas, but the description is too broad and currently triggers on unrelated database queries.",
      scores: {
        description:              2,
        domainSpecificity:        4,
        contextEfficiency:        4,
        scopeCoherence:           3,
        instructionCalibration:   5,
        structureSize:            3,
        patternsUsed:             5,
        proceduresVsDeclarations: 4,
        organisationalValue:      5,
        novelty:                  3,
        polishDocumentation:      3,
      },
      highlights: [
        "Plan-validate-execute pattern is correctly implemented with a real validation script.",
        "Prescriptive commands for the migration sequence prevent the most common ordering mistakes.",
      ],
      blockers: [
        "Description triggers on general SQL queries — add boundary language to exclude read-only operations.",
      ],
      topImprovement: "Rewrite the description to scope it explicitly to schema-altering operations so it stops false-triggering on SELECT queries.",
    },
    {
      name: "meeting-notes-formatter",
      author: "dave",
      reason: "Interesting idea but the skill currently adds little beyond what the agent can do without it — the instructions are almost entirely generic.",
      scores: {
        description:              3,
        domainSpecificity:        2,
        contextEfficiency:        2,
        scopeCoherence:           4,
        instructionCalibration:   2,
        structureSize:            4,
        patternsUsed:             2,
        proceduresVsDeclarations: 2,
        organisationalValue:      3,
        novelty:                  3,
        polishDocumentation:      2,
      },
      highlights: [
        "Good scope — does one thing and does not try to do too much.",
      ],
      blockers: [],
      topImprovement: "Replace the generic formatting advice with an organisation-specific output template and real examples of good vs bad meeting notes from your actual team.",
    },
    {
      name: "slack-digest",
      author: "eve",
      reason: "Early-stage submission with a genuine use case but needs significant domain specificity and a working example before it can be used reliably.",
      scores: {
        description:              3,
        domainSpecificity:        2,
        contextEfficiency:        3,
        scopeCoherence:           3,
        instructionCalibration:   2,
        structureSize:            5,
        patternsUsed:             1,
        proceduresVsDeclarations: 2,
        organisationalValue:      4,
        novelty:                  4,
        polishDocumentation:      2,
      },
      highlights: [
        "High organisational value — Slack digest is a frequent request from every team.",
        "File is well under the 500-line limit with no bloat.",
      ],
      blockers: [
        "No example output provided — agent has no template to pattern-match against.",
        "Slack channel naming conventions are not documented, causing inconsistent results.",
      ],
      topImprovement: "Add a concrete output template and document the internal channel naming scheme (e.g. #team-frontend vs #frontend) so the agent can reference the right channels.",
    },
  ]
}
</script>"""

# The agent-editable section is wrapped by two delimiter comments.
# We replace everything between (and including) the <script>...</script> tags
# that sit between those two comment blocks.
pattern = re.compile(
    r'(<!-- ═+\s*\n\s*AGENT:.*?═+ -->)\n'   # opening delimiter comment
    r'.*?'                                    # existing data block (any content)
    r'(\n<!-- ═+\s*\n\s*END OF AGENT-EDITABLE SECTION.*?═+ -->)',
    re.DOTALL,
)

if not pattern.search(content):
    print("Error: could not locate the agent-editable section in the template.", file=sys.stderr)
    sys.exit(1)

new_content = pattern.sub(r'\1\n' + SAMPLE_BLOCK + r'\2', content)

with open(path, "w", encoding="utf-8") as f:
    f.write(new_content)

print(f"Reset complete: {path}")
PYEOF
