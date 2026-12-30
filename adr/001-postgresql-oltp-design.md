# ADR 001: PostgreSQL OLTP Schema Design Decisions

- **Status:** Accepted
- **Date:** 2026-12-30
- **Author:** Rosario Coronado (Technical PM & Data Architect)
- **Sprint:** Sprint 1 — Foundations, Architecture & Database Design
- **Related Artifacts:** [`sql/oltp_schema.sql`](../../sql/oltp_schema.sql), [`docs/oltp_erd.png`](../oltp_erd.png)

---

## Context

The *IT Operations & Project Risk Intelligence Platform* requires a transactional (OLTP) database capable of storing operational data across 7 core entities (`teams`, `members`, `projects`, `sprints`, `tasks_issues`, `incidents`, and `status_history`).

This schema must:
1. Enforce strict data integrity (3NF) to reliably feed a downstream OLAP Star Schema and Machine Learning models in Sprints 3–4.
2. Track every state transition over time to accurately compute Agile and ITIL metrics (**Cycle Time**, **Lead Time**, and **SLA compliance**).
3. Remain simple, readable, and easy to maintain for a single-developer MVP executed within an 8-week schedule.

---

## Decision

We will implement the transactional database in **PostgreSQL** applying the following design standards:

1. **Use `SERIAL` integer primary keys instead of `UUID`:**  
   All tables use auto-incrementing integer identifiers (`SERIAL PRIMARY KEY`) for the MVP phase.

2. **Use `VARCHAR` with `CHECK` constraints instead of rigid PostgreSQL `ENUM` types:**  
   Categorical fields such as `status`, `priority`, `severity`, `seniority`, and `issue_type` are validated via inline `CHECK (column IN (...))` constraints.

3. **Use `TIMESTAMPTZ` (timestamp with time zone) for all temporal fields:**  
   Columns like `created_at`, `closed_at`, `reported_at`, `resolved_at`, and `changed_at` are explicitly stored with time-zone awareness in UTC.

4. **Include a dedicated `status_history` audit table:**  
   Every status change for both tasks and incidents is recorded as an immutable event (`entity_type`, `entity_id`, `old_status`, `new_status`, `changed_by`, `changed_at`).

5. **Resolve the circular reference between `teams` and `members` via `ALTER TABLE`:**  
   `members.team_id` references `teams.team_id`, while `teams.lead_id` is added afterward as a foreign key referencing `members.member_id` with `ON DELETE SET NULL`.

6. **Create targeted B-Tree indexes on foreign keys and time-series columns:**  
   Indexes are defined on `team_id`, `project_id`, `sprint_id`, `assignee_id`, `status`, `reported_at`, and `(entity_type, entity_id)` in `status_history`.

---

## Consequences

### Positive
- **High Developer Velocity:** `SERIAL` keys make SQL queries, manual testing, and debugging significantly faster and easier to read.
- **Schema Flexibility:** Adding or modifying workflow statuses (e.g., adding `"On Hold"` or `"Ready for QA"`) requires a simple constraint update rather than complex PostgreSQL `ENUM` migrations.
- **Time-Zone Accuracy:** `TIMESTAMPTZ` eliminates daylight saving or regional offset bugs when calculating **Cycle Time**, **Lead Time**, and **MTTR** across distributed teams.
- **ML-Ready Data:** The `status_history` table provides granular historical transitions needed for feature engineering in Sprint 3.

### Negative / Trade-offs
- **Distributed Scalability:** `SERIAL` keys are sequential and predictable, which would require refactoring (or adding public `UUID` columns) if the system ever moves to a multi-region, distributed architecture or exposes public-facing IDs.
- **Index Overhead:** Additional indexes slightly increase write latency on high-volume `INSERT`/`UPDATE` operations, though this is negligible at MVP scale.
- **Polymorphic Reference in `status_history`:** Using `(entity_type, entity_id)` does not enforce a native foreign key constraint at the database level; referential integrity must be validated in the ETL/API layer.

---

## Alternatives Considered

- **`UUID` (v4) Primary Keys:** Rejected for v1.0 because it increases index size, reduces readability during debugging, and adds unnecessary complexity for a local Docker MVP.
- **PostgreSQL `ENUM` Types:** Rejected because altering or removing enum values in production migrations is cumbersome compared to updating `CHECK` constraints.
- **Storing only current `status` without `status_history`:** Rejected because overwriting state loses historical timing data, making it impossible to calculate true Cycle Time, bottleneck duration, or delay prediction features.