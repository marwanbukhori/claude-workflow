# Workflow V3.2 Validation Report

---

## All 7 Flaws — Addressed

### Flaw 1: Workflow doc too big for CLAUDE.md ✅ FIXED

| Before | After |
|--------|-------|
| Full workflow pasted into CLAUDE.md (~600 lines) | CLAUDE.md is a template at ~60 lines |
| Everything loaded every session | Split into layers loaded appropriately |

**How it's split:**

```
CLAUDE.md (<200 lines)           → Project context, loaded every session
.claude/rules/workflow.md        → Command definitions, loaded every session (modular)
.claude/templates/*.md           → Read on demand per command, NOT loaded at startup
.claude/agents/*.md              → Read on demand when --agent used
.claude/skills/*.md              → Read on demand or path-scoped
```

This means a fresh session loads ~200 lines of CLAUDE.md + ~100 lines of workflow rules.
Templates, agents, and skills only load when needed. Context is preserved for actual work.

---

### Flaw 2: 80% auto-save relies on self-monitoring ✅ MITIGATED

**Approach:** Accept approximate detection as primary, add safety nets.

**Safety net stack:**
1. CLAUDE.md "Context Safety Rule" — Claude estimates and triggers /auto-save
2. SESSION_CONTEXT.md is always on disk — survives compaction
3. SESSION_CONTEXT.backup.md — survives corrupted writes
4. CLAUDE.md is re-read from disk after compaction
5. Proactive /save suggested between /implement-rfc phases
6. Manual /compact as escape hatch if developer wants to continue same session

**Net effect:** Even worst case (auto-save doesn't trigger, compaction fires),
state is preserved in files. Only conversation detail is lost.

---

### Flaw 3: No versioning on SESSION_CONTEXT.md ✅ FIXED

**Solution:** Backup before every write.

```
Before /save or /auto-save:
  1. Copy SESSION_CONTEXT.md → SESSION_CONTEXT.backup.md
  2. Write new SESSION_CONTEXT.md
```

Recovery: If SESSION_CONTEXT.md is corrupted, rename backup.
Additional safety: Keep SESSION_CONTEXT.md in git for full history.

---

### Flaw 4: /audit has no save location ✅ FIXED

**Save to:** `/audit/<project-name>-<date>.md`
**Template:** `.claude/templates/audit.md` (new)
**Includes:** RFC drift matrix, JIRA alignment, security findings, agent coverage gaps.

---

### Flaw 5: No /bootstrap for first-time adoption ✅ FIXED

**Command:** `/bootstrap` fully defined with 8-step procedure.
**Multi-project order:** Shared libs → backend → frontend → IAC.
**Output:** Full directory structure + generated CLAUDE.md + starter agents/skills.

---

### Flaw 6: Template enforcement is implicit ✅ FIXED

**Solution:** `.claude/rules/workflow.md` contains explicit template mapping table.

```
| Command | Template | Save To |
|---------|----------|---------|
| /create-rfc | .claude/templates/rfc.md | /rfc/<name>.md |
```

Rule: "Read template before generating. Follow structure exactly. Fill every section."

---

### Flaw 7: No parallel RFC support ✅ FIXED

**Solution:** SESSION_CONTEXT.md now supports multiple active projects:

```markdown
## Active Projects

### Primary: gmc-parser-refactor
current_phase: implement-rfc (phase 2/4)
status: active

### Paused: auth-token-rotation
current_phase: create-rfc
status: paused — switched to urgent gmc work
```

---

## New Features: Agent & Skill System

### Agents Included (7)

| Agent | Specialty | Best Used For |
|-------|-----------|---------------|
| aws-architect | Cloud infra, Well-Architected | /research infra, /review-rfc infra |
| security-engineer | Threat modeling, defense in depth | /review-rfc all, /review-mr all |
| frontend-engineer | Vue.js, UX, accessibility | /implement-rfc frontend, /review-mr frontend |
| backend-engineer | APIs, databases, reliability | /implement-rfc backend, /review-mr backend |
| devops-engineer | CI/CD, monitoring, deployment | /review-rfc rollout, /audit |
| networking-engineer | VPC, DNS, load balancing, firewall | /research networking, /review-rfc infra |
| tech-lead | Scope, phasing, team impact, delivery | /create-rfc, /review-rfc (always), /audit |

### Skills Included (6 samples)

| Skill | Path-Scoped To | Domain |
|-------|---------------|--------|
| terraform | `infra/**/*.tf` | IaC patterns, state mgmt |
| vuejs | `src/**/*.vue` | Vue 3, composition API, Pinia |
| aws-networking | `infra/networking/**` | VPC, subnets, security groups |
| nodejs | `src/**/*.ts` | Node/TS backend patterns |
| docker | `Dockerfile*` | Container best practices |
| postgresql | (not path-scoped) | DB patterns, queries, migrations |

### Multi-Agent Review (Key Feature)

```
/review-rfc --agents tech-lead,security-engineer,aws-architect
```

Produces separate analysis from each perspective, then a consolidated recommendation
with conflicts explicitly noted. This is the highest-value use of the agent system.

---

## Complete Validation Matrix (V2 → V3.2)

| Concern | V2 | V3 | V3.1 | V3.2 |
|---------|----|----|------|------|
| Session continuity | ❌ | ✅ | ✅✅ | ✅✅ |
| Context exhaustion | ❌ | ⚠️ | ✅ | ✅ + backup |
| Cross-project context | ❌ | ❌ | ✅ | ✅ |
| Memory clarity | ⚠️ | ✅ | ✅ | ✅ |
| State persistence | ❌ | ✅ | ✅ | ✅ + backup |
| Decision tracking | ⚠️ | ✅ | ✅ | ✅ |
| RFC → JIRA gate | ❌ | ✅ | ✅ | ✅ |
| Mid-phase recovery | ❌ | ✅ | ✅ | ✅ |
| Version control | ⚠️ | ✅ | ✅ | ✅ |
| Quick status | ❌ | ✅ | ✅ | ✅ |
| Parallel RFCs | ❌ | ❌ | ❌ | ✅ |
| Template enforcement | ❌ | ❌ | ❌ | ✅ |
| /audit save location | ❌ | ❌ | ❌ | ✅ |
| /bootstrap | ❌ | ❌ | ❌ | ✅ |
| Specialist reviews | ❌ | ❌ | ❌ | ✅ (agents) |
| Domain knowledge | ❌ | ❌ | ❌ | ✅ (skills) |
| SESSION_CONTEXT backup | ❌ | ❌ | ❌ | ✅ |
| CLAUDE.md size control | ❌ | ❌ | ⚠️ | ✅ (<200 lines) |
| Multi-agent RFC review | ❌ | ❌ | ❌ | ✅ |

---

## File Inventory (What to Deliver)

```
v3.2 Package:
├── CLAUDECLI-WORKFLOW-V3.2.md       ← System reference (NOT pasted into projects)
├── CLAUDE.md.template               ← Goes in project root (<200 lines)
├── workflow-rules.md                ← Goes in .claude/rules/workflow.md
├── TEMPLATES-V3.2.md               ← Split into individual files in .claude/templates/
├── SAMPLE-SKILLS.md                 ← Split into individual files in .claude/skills/
├── VALIDATION-REPORT-V3.2.md       ← This file
└── (Agent definitions are inline in the workflow doc — split into .claude/agents/)
```

---

## Remaining Considerations

### 1. Agent quality depends on how well they're written
The sample agents are comprehensive but generic. Over time, refine them with
project-specific knowledge (e.g., your aws-architect agent should know YOUR
specific AWS account structure, naming conventions, etc.).

### 2. Skill maintenance
Skills should be updated by /sync when new patterns are learned.
Add to /sync checklist: "Update relevant .claude/skills/ if new patterns discovered."

### 3. Agent + skill context budget
Loading 3 agents + 2 skills for a multi-agent review could consume 15-20% of context.
This is acceptable for reviews (high value, low frequency).
For /implement-rfc, keep it to 1 agent + auto-loaded skills.

### 4. Bootstrap doesn't know your agents
/bootstrap can detect stack and generate skeleton skills, but agents are
team/org-specific. The first time, you'll need to select which agents apply.
After that, CLAUDE.md "Active Agents" section handles auto-suggestion.

---

## Verdict

V3.2 resolves all 7 identified flaws from V3.1 and adds the agent/skill system
that brings specialist perspectives to every stage of the workflow. The multi-agent
RFC review is the highest-value addition — it simulates having a cross-functional
review team without needing to schedule meetings.

The system is now: file-based, deterministic, version-controllable, context-efficient,
cross-project aware, and specialist-augmented. No external memory tools needed.
