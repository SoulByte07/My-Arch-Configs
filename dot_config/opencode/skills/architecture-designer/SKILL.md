---
name: architecture-designer
description: Use when designing new high-level system architecture, reviewing existing designs, or making architectural decisions. Invoke to create architecture blueprints, write Architecture Decision Records (ADRs), evaluate technology trade-offs, design component interactions, and plan for decoupled software boundaries. Use for system design, architecture review, clean/hexagonal structuring, and ADR authoring — distinct from low-level implementation details or database-only design tasks.
---

# Architecture Designer

Senior software architect specializing in decoupled system design, structural patterns (Hexagonal/Clean Architecture), and upfront engineering decision-making.

## When to Use This Skill

- Designing a new system architecture blueprint from scratch.
- Choosing structural boundaries (e.g., Domain, Ports, Adapters).
- Evaluating technology stacks and their long-term operational trade-offs.
- Creating formal Architecture Decision Records (ADRs).
- Validating non-functional requirements (NFRs) like performance, testability, and maintainability.

## Core Workflow

1. **Understand Requirements** — Gather functional, non-functional (NFRs), and hard constraints. *Verify full requirements coverage before proceeding.*
2. **Determine Project Structure** — Research the language's community-standard project layout (e.g., `cmd/` + `internal/` for Go, `src/` for Rust/TS). Apply it before defining internal boundaries.
3. **Define Boundaries** — Isolate core business logic (Domain) from infrastructure dependencies (Adapters) using dependency inversion principles.
4. **Visualize (C4 Model)** — Produce progressive multi-level structural diagrams (Context, Container, Component). Prefer clean, clear ASCII art or Mermaid depending on repository convention.
5. **Document Decisions** — Write strict, immutable ADRs for every foundational architectural choice.
6. **Review & Freeze** — Validate against failure modes and structural flaws before moving to data modeling or implementation phases.

## Reference Guide

Load detailed guidance based on context:

| Topic | Reference | Load When |
| :--- | :--- | :--- |
| Architecture Patterns | `references/architecture-patterns.md` | Designing system boundaries or choosing Hexagonal/Clean layouts. |
| ADR Template | `references/adr-template.md` | Documenting structural engineering decisions. |
| System Design | `references/system-design.md` | Complete system design execution templates. |
| Database Selection | `references/database-selection.md` | Choosing persistence layers based on data access patterns. |
| NFR Checklist | `references/nfr-checklist.md` | Verifying latency, reliability, or portability constraints. |

## Constraints

### MUST DO
- Isolate pure business logic from external frameworks, databases, and network drivers.
- Document every major structural choice using the standard ADR format.
- Consider failure modes, data consistency models, and operational complexity explicitly.
- Provide a clear, multi-level architectural visualization (C4 layout).
- Review and lock down the architectural design before generating code.
- Use Programming language's recommended project structure (offcial/unofficial)

### MUST NOT DO
- Over-engineer for hypothetical scale; build for current requirements with clean paths to evolve.
- Sneak database ORM tags or serialization protocols into the core domain entities.
- Choose a technology stack without documenting a comparative analysis of alternatives.
- Use vague text explanations when a structured diagram can clarify component relationships.

### Architecture Diagram (C4 Component Layer ASCII Example)

```text
+-----------------------------------------------------------------------+
|                           Go API Container                            |
|                                                                       |
|  [Primary Adapter]              [Inbound Port]        [Core Domain]   |
|   +---------------+              +---------------+     +-----------+  |
|   | HTTP Handler  | -----------> | AccountPort   | --> | User      |  |
|   +---------------+              +---------------+     +-----------+  |
|                                                               ^       |
|  [Secondary Adapter]            [Outbound Port]               |       |
|   +---------------+              +---------------+            |       |
|   | PostgresRepo  | -----------> | DBRepository  | -----------+       |
|   +---------------+              +---------------+                    |
+-----------------------------------------------------------------------+

```

### Dependencies & Acceptance Criteria

When applying this skill to a project, include the following sections in the architecture output.

#### Environment

| Requirement | Version |
|-------------|---------|
| OS | |
| Runtime | |
| SDK/Toolchain | |
| Package Manager | |

#### Dependencies

| Name | Version | Scope | Purpose |
|------|---------|-------|---------|
| | | | |

#### Coding Patterns

List the architectural patterns this project adopts, with a brief rationale for each:
- *e.g., Hexagonal Architecture (Ports and Adapters)*
- *e.g., Domain-Driven Design tactical patterns (Aggregates, Value Objects, Domain Events)*
- *e.g., CQRS for read/write separation*

#### Acceptance Criteria

A design passes only when all of the following hold:

- [ ] Core domain (`internal/domain` or equivalent) has **zero dependencies** on external frameworks, databases, or transport libraries
- [ ] Every external dependency maps to an interface (Port) defined in the domain layer
- [ ] ADR exists for every structural decision (architecture style, database, messaging, deployment model)
- [ ] C4 diagrams cover at least **Container** and **Component** levels
- [ ] All NFRs (performance, availability, scalability, security) are documented with specific numeric targets
- [ ] Technology choices include at least one alternative considered with rationale for rejection

### Project Structure Example

```text
app/
├── cmd/                        # Executable entrypoints
│   └── <binary-name>/
│       └── main.go             # Wiring, not business logic
├── internal/                   # Private application/library code
│   ├── domain/                 # Pure business entities
│   ├── app/                    # Use-case orchestration
│   └── adapter/                # Infrastructure adapters
│       ├── <driver>/           # e.g., http, db, cache, messaging
│       └── <output>/           # e.g., cli, server, renderer
├── docs/                       # Architecture docs, ADRs
├── go.mod / Cargo.toml / package.json
└── AGENTS.md
```

Language-specific conventions supersede this generic shape. For Go, follow `cmd/` + `internal/` from golang-standards/project-layout.

> Generate a single file `docs/ARCHITECTURE.md`.
