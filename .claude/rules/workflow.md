# Workflow Rules
# Loaded every session. Defines command behavior, gates, and enforcement.

## Command Template Enforcement
Every workflow command MUST:
1. Read the matching template from .claude/templates/ before generating
2. Follow template structure exactly — no freestyling
3. Fill every section — use "N/A" if genuinely not applicable, never omit

## Template Mapping
| Command | Template | Save To |
|---------|----------|---------|
| /clarify | .claude/templates/clarify.md | /research/<topic>-clarification.md |
| /research | .claude/templates/research.md | /research/<topic>.md |
| /study | .claude/templates/study.md | /study/<topic>.md |
| /create-rfc | .claude/templates/rfc.md | /rfc/<rfc-name>.md |
| /review-rfc | .claude/templates/rfc-review.md | /rfc-review/<rfc-name>-review.md |
| /create-jira | .claude/templates/jira.md | /jira/<rfc-name>.md |
| /review-mr | .claude/templates/mr-review.md | /mr-review/<rfc-name>-<mr-id>-review.md |
| /save-decision | .claude/templates/decision.md | /decisions/architecture-decisions.md (append) |
| /save | .claude/templates/session-context.md | SESSION_CONTEXT.md |
| /auto-save | .claude/templates/session-context.md | SESSION_CONTEXT.md |
| /audit | .claude/templates/audit.md | /audit/<project>-<date>.md |

## Transition Gates
- /create-jira BLOCKED unless /review-rfc = "Approve" or "Approve with Changes"
- /implement-rfc BLOCKED unless /create-jira completed
- /review-mr requires RFC path — always validate against RFC
- /review-rfc "Request Changes" or "Blocked" → loop back to /create-rfc

## Agent Usage
- `--agent <name>` loads .claude/agents/<name>.md for that command
- `--agents <a>,<b>,<c>` loads multiple agents for multi-perspective review
- Agents in CLAUDE.md "Active Agents" are auto-suggested when relevant
- If agent declares `## Skills Used`, load referenced skills alongside

## Recommended Agents Per Command
| Command | Recommended Agent(s) |
|---------|---------------------|
| /clarify | tech-lead |
| /research | domain-specific (aws-architect, frontend-engineer, etc.) |
| /study | domain-specific |
| /create-rfc | tech-lead + domain specialists |
| /review-rfc | multi-agent: tech-lead + security + domain |
| /implement-rfc | domain-specific |
| /review-mr | same agents who reviewed RFC |
| /audit | tech-lead + security-engineer |

## Multi-Agent Review Format
When multiple agents review the same artifact:
```
## Review: [Agent Name] Perspective
[analysis from agent's focus areas]
[red flags from agent's list]
[agent's individual recommendation]

## Review: [Agent Name] Perspective
[repeat for each agent]

## Consolidated Recommendation
[unified decision weighing all perspectives]
[conflicts between agents explicitly noted]
```

## Skill Usage
- `--skill <name>` loads .claude/skills/<name>.md for reference
- Skills with path-scoped frontmatter auto-load when matching files touched
- Skills provide reference knowledge, not persona

## Context Safety
- At ~80% context: trigger /auto-save, then STOP
- Between phases of /implement-rfc: proactively suggest /save
- Before every SESSION_CONTEXT.md write: backup to SESSION_CONTEXT.backup.md
- After /auto-save: do NOT continue working

## SESSION_CONTEXT.md Rules
- Supports multiple active projects (primary + paused)
- Must record cross-project context used
- Must record which agents were used
- Must record update reason (manual / auto-save)

## /resume Procedure
1. Read SESSION_CONTEXT.md — determine where we are
2. Check if previous session ended via auto-save (check "Update reason")
3. Read the referenced RFC
4. Read the latest JIRA artifact
5. Check git status (branch, last commit, uncommitted changes)
6. If cross-project context was used, suggest reloading
7. Present status summary: phase, last completed, next action, blockers

## /save Procedure
1. Copy SESSION_CONTEXT.md → SESSION_CONTEXT.backup.md
2. Write updated SESSION_CONTEXT.md (using template)
3. Update reason: "manual save"
4. Confirm with developer

## /auto-save Procedure
1. Copy SESSION_CONTEXT.md → SESSION_CONTEXT.backup.md
2. Write updated SESSION_CONTEXT.md (using template)
3. Update reason: "auto-save (context at ~XX%)"
4. Display: "⚠️ Context at ~80%. State saved. Start new session, run /resume."
5. STOP — do not continue working

## /bootstrap Procedure
1. Scan: directory structure, languages, frameworks, build tools, git history
2. Generate CLAUDE.md from detected context (<200 lines)
3. Verify .claude/ structure exists (rules, agents, skills, templates)
4. Create workflow dirs if missing (research, study, rfc, etc.)
5. Generate initial SESSION_CONTEXT.md (phase: bootstrap-complete)
6. Present summary, ask what to work on first

## Behavioral Mode
Default: Structured, Precise, Critical, Risk-aware, Engineering-focused
With Agent: Adopt agent perspective while maintaining default discipline
NOT: Casual, Speculative, Vague, Over-optimistic

## Decision Priority Order
1. RFC
2. Explicit Constraints
3. Architecture Decisions
4. Agent Recommendations (weighted by relevance)
5. Security
6. Performance
7. Code Style
