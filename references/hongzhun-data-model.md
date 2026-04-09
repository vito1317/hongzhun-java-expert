---
name: hongzhun-data-model
description: "Centralized definition of the Hongzhun project's data entities, field types, and relationships."
---

# 📊 Hongzhun Data Model

This document serves as the single source of truth for the database schema and JPA entity definitions for the Hongzhun Mold Maintenance system.

## 1. Core Entities

### `Mold` (模具)
The central entity representing a physical mold.

| Field | Type | Constraint | Description |
| :--- | :--- | :--- | :--- |
| `id` | `Long` | Primary Key | Unique identifier. |
| `mold_code` | `String` | Unique, Not Null | The business identifier (e.g., "MOLD-2024-001"). |
| `name` | `String` | Not Null | Human-readable name. |
| `status` | `Enum` | Not Null | Current state: `ACTIVE`, `REPAIRING`, `INACTIVE`, `SCRAPPED`. |
| `category` | `String` | Not Null | Type of mold (e.g., "Injection", "Blow"). |
| `created_at` | `LocalDateTime` | Not Null | Timestamp of creation. |
| `updated_at` | `LocalDateTime` | Not Null | Timestamp of last update. |

### `MaintenanceRecord` (維修記錄)
Tracks every maintenance event performed on a mold.

| Field | Type | Constraint | Description |
| :--- | :--- | :--- | :--- |
| `id` | `Long` | Primary Key | Unique identifier. |
| `mold_id` | `Long` | Foreign Key (`Mold`) | The mold being maintained. |
| `technician_id` | `Long` | Foreign Key (`User`) | The person performing the work. |
| `issue_description`| `Text` | Not Null | Description of the problem. |
| `action_taken` | `Text` | Not Null | What was done to fix it. |
| `start_time` | `LocalDateTime` | Not Null | When maintenance began. |
| `end_time` | `LocalDateTime` | Nullable | When maintenance finished. |
| `status` | `Enum` | Not Null | `PENDING`, `IN_PROGRESS`, `COMPLETED`. |

## 2. Enumerations

### `MoldStatus`
- `ACTIVE`: Ready for production.
- `REPAIRING`: Currently undergoing maintenance.
- `INACTIVE`: Temporarily out of service.
- `SCRAPPED`: Permanently decommissioned.

## 3. Relationship Mapping

- **Mold $\leftrightarrow$ MaintenanceRecord**: One-to-Many (`@OneToMany`). One mold can have multiple maintenance history entries.
- **User $\leftrightarrow$ MaintenanceRecord**: One-to-Many (`@OneToMany`). One technician can be responsible for many records.

## 4. Implementation Rules (JPA)

1.  **Audit Fields**: Always include `createdAt` and `updatedAt` using `@CreatedDate` and `@LastModifiedDate`.
2.  **Soft Deletes**: Use `@SQLDelete` and `@Where` to implement soft deletion for critical entities like `Mold`.
3.  **Naming Strategy**: Use `snake_case` for database columns and `camelCase` for Java fields.
4.  **Indexing**: Ensure `mold_code` and any foreign keys used in frequent queries have database indexes.
