# 🔥 CLAUDECLI — AI Engineering Workflow v3.2

A structured, artifact-driven development workflow for Claude Code that replaces chat memory with file-based memory, enforces RFC-driven development, and brings specialist AI agents to every stage of your engineering process.

## Why This Exists

Claude Code sessions are stateless — every new session starts from scratch. This workflow solves that by:

- **File-based memory** — `CLAUDE.md` for project knowledge, `SESSION_CONTEXT.md` for state
- **Structured pipeline** — research → RFC → review → JIRA → implement → sync
- **Specialist agents** — AWS architect, security engineer, frontend/backend engineers review your work
- **Domain skills** — Terraform, Vue.js, Node.js, Docker knowledge loaded on demand
- **Auto-save** — state persisted before context exhaustion, never lose progress
- **Cross-project context** — reference other projects without switching sessions

## Quick Start

### Option A: Copy to your project

```bash
git clone https://github.com/<your-org>/claudecli-workflow.git

# Copy into your existing project
cp -r claudecli-workflow/.claude /path/to/your/project/
cp claudecli-workflow/CLAUDE.md.template /path/to/your/project/CLAUDE.md
cd /path/to/your/project
mkdir -p research study rfc rfc-review jira mr-review audit decisions
touch decisions/architecture-decisions.md
```

### Option B: Use the setup script

```bash
cd /path/to/your/project
bash /path/to/claudecli-workflow/setup.sh
```

### Option C: Bootstrap from within Claude Code

```bash
cd /path/to/your/project
claude

> /bootstrap
```

Claude scans your codebase and generates everything automatically.

### After Setup

1. Edit `CLAUDE.md` with your project details
2. Create `CLAUDE.local.md` with your personal dev preferences
3. Start working:

```bash
claude

> /resume          # Load state (or start fresh)
> /clarify ...     # Define the problem
> /research ...    # Investigate
> /create-rfc ...  # Write implementation plan
> /save            # Persist state before ending
```

---

## Workflow Commands

| Command | Purpose | Output |
|---------|---------|--------|
| `/clarify` | Eliminate ambiguity before starting | Clarification doc |
| `/research` | Investigate a problem or technology | Research findings |
| `/study` | Create a developer learning guide | Study guide |
| `/create-rfc` | Write implementation contract | RFC document |
| `/review-rfc` | Review RFC (supports multi-agent) | Review with decision |
| `/create-jira` | Create Epic + tasks from approved RFC | JIRA artifact |
| `/implement-rfc` | Implement by phase, following RFC | Code + tests + MR |
| `/review-mr` | Review MR against RFC | MR review |
| `/sync` | Finalize cycle, extract lessons | Updated CLAUDE.md |
| `/audit` | System-level validation | Audit findings |
| `/resume` | Reconstruct state from artifacts | Status summary |
| `/save` | Persist session state (manual) | Updated SESSION_CONTEXT.md |
| `/auto-save` | Persist state at ~80% context | Updated SESSION_CONTEXT.md |
| `/save-decision` | Record architecture decision | Decision log entry |
| `/status` | Quick project state check | Brief summary |
| `/bootstrap` | First-time project setup | Full .claude/ structure |

### Workflow Flow

```
/clarify → /research → /create-rfc → /review-rfc → /create-jira
                                          │
                                    ┌─────┴─────┐
                                    │  Approved? │
                                    └─────┬─────┘
                                     No ↙   ↘ Yes
                              /create-rfc    /create-jira
                              (with feedback)      │
                                                   ▼
                                          /implement-rfc (by phase)
                                                   │
                                              /review-mr
                                                   │
                                                /sync
```

### Transition Gates

- `/create-jira` → **blocked** until `/review-rfc` approves
- `/implement-rfc` → **blocked** until `/create-jira` completed
- `/review-mr` → requires RFC path, always validates against RFC

---

## Agent System

Agents are specialist personas Claude adopts for specific tasks.

### Available Agents

| Agent | File | Specialty |
|-------|------|-----------|
| AWS Solutions Architect | `aws-architect.md` | Cloud infra, Well-Architected Framework |
| Security Engineer | `security-engineer.md` | Threat modeling, defense in depth |
| Frontend Engineer | `frontend-engineer.md` | Vue.js, UX, accessibility |
| Backend Engineer | `backend-engineer.md` | APIs, databases, reliability |
| DevOps Engineer | `devops-engineer.md` | CI/CD, monitoring, deployment |
| Network Engineer | `networking-engineer.md` | VPC, DNS, load balancing |
| Tech Lead | `tech-lead.md` | Scope, phasing, team impact |

### Using Agents

```bash
# Single agent
> /research --agent aws-architect vpc-design-options

# Multi-agent RFC review (the killer feature)
> /review-rfc --agents tech-lead,security-engineer,aws-architect

# Agent with implementation
> /implement-rfc --agent backend-engineer
```

Multi-agent review produces separate analysis from each perspective, then a consolidated recommendation with any conflicts explicitly noted.

### Creating Custom Agents

Add a markdown file to `.claude/agents/`:

```markdown
# Agent: Database Administrator

## Perspective
You are a senior DBA focused on data integrity, query performance,
and operational reliability.

## Review Focus
- Schema design, indexes, constraints
- Query patterns: N+1, full table scans
- Migrations: reversible, zero-downtime

## Red Flags
- Missing foreign key constraints
- No index on frequently queried columns
- Irreversible migrations
```

---

## Skill System

Skills are domain knowledge files loaded on demand or by file-path matching.

### Available Skills

| Skill | File | Auto-loads On |
|-------|------|---------------|
| Terraform | `terraform.md` | `*.tf` files |
| Vue.js | `vuejs.md` | `*.vue` files |
| AWS Networking | `aws-networking.md` | `infra/networking/**` |
| Node.js | `nodejs.md` | `*.ts`, `*.js` files |
| Docker | `docker.md` | `Dockerfile*` |
| PostgreSQL | `postgresql.md` | Manual / `--skill` |

### Creating Custom Skills

```markdown
---
paths:
  - "src/queue/**"
---
# Skill: RabbitMQ

## Core Patterns
- Use topic exchanges for flexible routing

## Anti-Patterns
- Fan-out without message TTL

## Gotchas
- Connection recovery needs automatic reconnection
```

---

## Memory System

```
┌──────────────────────────────────────────────┐
│  CLAUDE.md (<200 lines)                      │ ← Every session
│  Project context, conventions, safety rules   │
├──────────────────────────────────────────────┤
│  .claude/rules/workflow.md                   │ ← Every session
│  Commands, gates, template enforcement        │
├──────────────────────────────────────────────┤
│  CLAUDE.local.md (gitignored)                │ ← Every session
│  Developer-specific preferences               │
├──────────────────────────────────────────────┤
│  SESSION_CONTEXT.md                          │ ← Read by /resume
│  Current state, progress, blockers            │
├──────────────────────────────────────────────┤
│  .claude/agents/ (on demand)                 │ ← With --agent
│  Specialist personas                          │
├──────────────────────────────────────────────┤
│  .claude/skills/ (on demand)                 │ ← By path or --skill
│  Domain knowledge                             │
└──────────────────────────────────────────────┘
```

### Session Lifecycle

```
Start:   CLAUDE.md + rules loaded → /resume reads SESSION_CONTEXT.md
During:  Agents/skills load on demand → /save between phases
End:     /save (manual) or /auto-save (at ~80% context) → new session → /resume
```

---

## Cross-Project Context

| Method | When | How |
|--------|------|-----|
| `@import` in CLAUDE.md | Always needed | `@../frontend/CLAUDE.md` |
| `/add-dir` | Occasional | `/add-dir ~/projects/frontend` |
| `--add-dir` at launch | Regular | `claude --add-dir ../frontend` |
| `.claude/settings.json` | Team-wide | `"additionalDirectories": ["../frontend"]` |

To load the other project's CLAUDE.md via `--add-dir`:

```bash
export CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1
claude --add-dir ~/projects/frontend
```

---

## Project Structure

```
your-project/
├── CLAUDE.md                       # Project memory (<200 lines)
├── CLAUDE.local.md                 # Your personal config (gitignored)
├── SESSION_CONTEXT.md              # Current state
├── SESSION_CONTEXT.backup.md       # Previous state (safety net)
├── .claude/
│   ├── settings.json
│   ├── rules/workflow.md           # Command definitions
│   ├── agents/                     # Specialist personas (7 included)
│   ├── skills/                     # Domain knowledge (6 included)
│   └── templates/                  # Document templates (10 included)
├── research/
├── study/
├── rfc/
├── rfc-review/
├── jira/
├── mr-review/
├── audit/
└── decisions/
    └── architecture-decisions.md
```

---

## Adoption Guide

### Single Project

1. Copy `.claude/` directory and `CLAUDE.md.template` to your project
2. Rename `CLAUDE.md.template` → `CLAUDE.md`, fill in details
3. Create workflow dirs: `mkdir -p research study rfc rfc-review jira mr-review audit decisions`
4. Start Claude Code → `/resume` or `/clarify`

### Multiple Projects (bootstrap order)

```
1. Shared libraries    → /bootstrap first
2. Backend services    → /bootstrap, @import shared libs
3. Frontend            → /bootstrap, @import shared libs
4. Infrastructure      → /bootstrap, @import all above
```

### For Teams

- Commit `.claude/` directory to repo (shared agents, skills, templates)
- Each dev creates their own `CLAUDE.local.md` (gitignored)
- Agents and skills evolve with the project via `/sync`

---

## FAQ

**Does this work with Claude.ai (web)?**
Designed for Claude Code CLI. Templates and workflow concepts are tool-agnostic, but CLAUDE.md auto-loading and path-scoped rules require Claude Code.

**How much context does it consume?**
CLAUDE.md + rules ≈ 5-8%. Agents and skills load on demand only.

**What if auto-save doesn't trigger?**
SESSION_CONTEXT.md is on disk — survives compaction. CLAUDE.md is re-read after compaction. Backup file preserves previous state.

---

## License

MIT
