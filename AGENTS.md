# AGENTS.md

## Purpose

This repository is an agent workspace for judging the [Flight Instructor](https://gitlab.com/nhsbsa/ddat/tooling/flight-instructor) agent-skills hackathon. It evaluates GitLab merge request submissions and produces a ranked HTML leaderboard.

## Prerequisites

The `glab` CLI must be authenticated before running any skill that accesses GitLab:

```bash
glab auth status
```

If not authenticated, ask the user to run `glab auth login` first.

## Output

The judging skill writes its results to `hackathon-results.html` in this directory.
