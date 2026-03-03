# SESSION_CONTEXT.md
# Last updated: [ISO-8601 timestamp]
# Update reason: [manual save | auto-save (context at ~XX%)]

## Active Projects

### Primary: [project-name]
current_phase: [clarify | research | study | create-rfc | review-rfc | create-jira | implement-rfc | review-mr | sync]
phase_step: [N of M, if applicable]
status: active

### [Paused Project Name] (if any)
current_phase: [phase]
status: paused — [reason]

## RFC Reference
rfc: [path to RFC file]
status: [draft | in-review | approved | rejected]
approved_date: [if applicable]

## JIRA State
epic: [JIRA-KEY]
tasks:
  - [KEY]: [done | in-progress | todo] — "[title]"

## Implementation Progress
branch: [branch name]
last_commit: [hash] — "[commit message]"
tests_passing: [true | false | not-yet-run]
mr_created: [true | false]
mr_status: [if created: draft | in-review | approved]

## Active Context
- [current blocker, active work item, or "none"]
- Next action: [what to do next]

## Agents Used This Session
- [agent]: [what it was used for]

## Cross-Project Context Used
- [project]: [reason loaded] (via [--add-dir | @import])

## Decisions Made This Cycle
- [decision summary — reference /decisions/ for full detail]

## Open Questions
- [question]
