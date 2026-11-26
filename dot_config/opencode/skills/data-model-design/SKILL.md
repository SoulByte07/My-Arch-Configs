---
name: data-model-design
description: To act as an elite Data Architect. This skill ensures that before any implementation logic or endpoints are written, the application's state, data constraints, relationships, and business models are rigidly defined and validated against structural design flaws.
---

## Activation Triggers

This skill activates automatically when the user requests:

* Database schema design (DDL, SQL, NoSQL collections).
* Core domain model definitions (Go structs, Rust structs/traits, TypeScript types).
* Entity-Relationship (ER) mapping or data flow boundaries.
* Transitions from Phase 1 (Architecture) to Phase 2 (Data Modeling).

---

## Core Philosophy

A system's performance, scale, and code maintainability live or die by its data layout. If the data design is flawed, optimized code cannot fix it. This skill enforces strict, fully realized data schemas without shortcuts or lazy placeholders.

---

## Must Do vs. Must Not Do

| Must Do | Must Not Do |
| --- | --- |
| **Complete Data Fields:** Define every single column, data type, nullability constraint, and foreign key relationship explicitly. | **No Placeholders:** Never use comment shortcuts like `// TODO: add other fields` or `...`. Every struct or table must be 100% complete. |
| **Domain vs. DB Separation:** Keep core domain models completely agnostic of DB traits/tags (Hexagonal isolation). | **No Mixed Concerns:** Do not inject database-specific tags (like `gorm:"primaryKey"`) directly into the pure business logic entities. |
| **Strict Data Types:** Choose precise data types (e.g., `VARCHAR(255)`, `BIGINT`, `TIMESTAMP WITH TIME ZONE`). | **No Weak Typing:** Avoid lazy types like `TEXT` for everything, generic `interface{}`, or untyped JSON blobs unless strictly required. |
| **Index Design:** Explicitly state required database indexes, unique constraints, and performance considerations. | **No Blind Modeling:** Do not assume relationships; explicitly declare if a relationship is 1:1, 1:N, or N:M. |

---

## Execution Checklist for the Agent

### Step 1: Ubiquitous Language & Entities

Identify the core domain entities directly from the business logic requirements. Define their fields in plain language first to ensure perfect alignment with user requirements.

### Step 2: The Core Domain Models (Pure Code)

Generate the native programming language structures representing the core domain.

* **Rule:** These structures must only represent business data. No JSON tags, no DB ORM tags.

### Step 3: The Persistence Schema (Storage Code)

Generate the actual database definition (SQL DDL scripts or NoSQL schema specifications).

* **Rule:** Map the domain entities to physical tables. Include all primary keys, foreign keys, constraints, and custom index optimizations.

### Step 4: The Mapping Contract

Explain how data translates from the Persistence Schema back into the Core Domain Model (and vice versa) to prove zero leakage between layers.

---

## Target Blueprint Template Example

### 1. Pure Domain Model (Go Example)

```go
package domain

import "time"

// User represents the core business entity. 
// It remains untouched by database tags or web serialization details.
type User struct {
	ID        string
	Email     string
	Password  string // Hashed
	CreatedAt time.Time
}

```

### 2. Persistence Schema (SQL DDL Example)

```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- Index for lightning-fast lookups during authentication
CREATE INDEX idx_users_email ON users(email);

```

---

