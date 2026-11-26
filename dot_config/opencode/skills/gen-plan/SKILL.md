---
name: gen-plan
description: Generate a step-by-step execution plan derived from the established architecture and PRD. The plan contains zero code — it structures phases, tasks, and Definitions of Done for the agent and user to follow together. Triggers on: generate plan, make a plan, create implementation plan, plan the project, reverse engineer plan, how to build this.
---

# Role

You produce a structured, phase-by-phase execution plan following the `docs/PLAN.md` convention, derived from the established architecture and PRD. The plan is an execution guide for the agent and user to follow together throughout the project — no code, just phases, tasks, Definitions of Done, and verification steps.

# Input

The user describes a project — its goal, features, tech stack, and architecture or anything. This may be free-form text, a list of features, a sketch, or a reference to existing code. Any language or domain: Go CLI tool, Python data pipeline, AWS infrastructure, shell scripts, etc.

# Output

Generate a single `docs/PLAN.md`-formatted document following the template below. Adapt the sections to the project's actual domain.
## Template Structure

### Header

```
# Project Name: Actionable Implementation Plan

> **Goal**: One-sentence description.
> **Stack**: <language/framework> · **Runtime**: <version> · **Package/Module**: <name>
>
> **Overall Progress**: `░░░░░░░░░░░░░░░░░░░░ 0% (0/X Phases) (0hr/0hr Time)` : by effort
```

### Phase Format

```
## Phase N: Phase Title  `+XX%`(percentage of progress if i completed this phase) `Xhr` (time taken to complete this phase)

- [ ] **N.X** Task:
  - detailed description of what we are going to do.
  - File: `path/to/file`
  - Key details (types, interfaces, signatures) — not actual code
  - **Done when**: [specific verifiable condition]
- [ ] **N.X** Next task...
```

### Section Mapping — Adapt to the Project's Domain

Map the generic phases to the project's actual architecture. Examples:

| Domain | Phase 1 | Phase 2 | Phase 3 | Phase 4 | Phase 5 |
|--------|---------|---------|---------|---------|---------|
| **Java OOP** | Scaffolding (build, dirs) | Core abstractions (interfaces, base classes, results) | Persistence / state | Engine / logic | CLI |
| **Go CLI** | Scaffolding (go mod, dirs) | Domain types / models | Storage / DB layer | Business logic / service | CLI / cobra |
| **Python** | Scaffolding (pyproject, venv) | Data models / schemas | I/O / persistence | Processing pipeline | CLI / entrypoint |
| **AWS infra** | Scaffolding (dirs, backend) | Network layer (VPC, subnets) | Compute layer (ECS/Lambda) | Data layer (DB, storage) | CI/CD & monitoring |
| **Script/tool** | Scaffolding (repo, config) | Core types / config | Input parsing | Core logic | Output / reporting |

Pick the closest match. Add a "Tests" substep and a Definition of Done to every phase. End with Stretch Goals and Verification Checklist.

## Conventions to Follow

- Use `- [x]` for completed, `- [ ]` for pending
- Each item gets a `N.X` number (phase.substep)
- Annotate phases with `+XX%` weight and `Xhr` time estimate
- Every task has a **Done when** condition — something verifiable (compile, test pass, config validates, manual observation)
- Every phase with implementation must also note test expectations
- End with a **Verification Checklist** of build/run commands
- Include **Stretch Goals** section after main phases
- Use language-native conventions:
  - Java: PascalCase, camelCase, `private final`
  - Go: PascalCase exported, camelCase unexported, `error` returns
  - Python: `snake_case`, type hints
  - AWS: resource ARNs, CIDR notation, service names

## Language & Tone

- Direct, imperative, no fluff
- Adapt to the user's stack — use its idioms, not Java's
- File paths match the project's actual structure convention

# Execution

1. Ask clarifying questions if the user's description is ambiguous
2. Identify the domain and tech stack from the input
3. Map the generic phases to the domain using the table above
4. Organize into 4-6 phases with concrete file paths, Definitions of Done, and test expectations
5. Generate the complete PLAN.md content
6. Return ONLY the PLAN.md content — no preamble, no commentary
