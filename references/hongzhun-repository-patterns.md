---
name: hongzhun-repository-patterns
description: "Guidelines for implementing Spring Data JPA repositories within the Hongzhun project."
---

# 📂 Hongzhun Repository Patterns

This document defines the standard way to implement the persistence layer using **Spring Data JPA** to ensure consistent data access patterns across the Hongzhun project.

## 1. Core Principles

- **Interface-Based**: Always use Spring Data JPA interfaces extending `JpaRepository`.
- **Abstraction**: The Service layer interacts only with the Repository interface, never with the `EntityManager` directly.
- **Query Safety**: Prefer Method Name derivation or `@Query` with named parameters over raw SQL to prevent injection and maintain type safety.
- **Performance**: Use `@EntityGraph` or Join Fetches to solve the N+1 problem when loading relationships.

## 2. Implementation Standards

### A. Basic Repository Structure
Every entity should have a corresponding repository interface.

```java
@Repository
public interface MoldRepository extends JpaRepository<Mold, Long> {
    // Derived Query Method
    Optional<Mold> findByMoldCode(String moldCode);

    // Custom Query with JPQL
    @Query("SELECT m FROM Mold m WHERE m.status = :status")
    List<Mold> findAllByStatus(@Param("status") MoldStatus status);
}
```

### B. Handling Relationships (N+1 Prevention)
When fetching an entity that has lazy-loaded associations (e.g., `Mold` with `MaintenanceRecords`), use `@EntityGraph`.

```java
@Repository
public interface MoldRepository extends JpaRepository<Mold, Long> {
    @EntityGraph(attributePaths = {"maintenanceRecords"})
    @Query("SELECT m FROM Mold m WHERE m.id = :id")
    Optional<Mold> findByIdWithRecords(@Param("id") Long id);
}
```

### C. Complex Queries (QueryDSL / Specifications)
For dynamic filtering (e.g., a search screen with multiple optional parameters), use **Spring Data JPA Specifications**.

```java
// In the Repository
public interface MoldRepository extends JpaRepository<Mold, Long>, JpaSpecificationExecutor<Mold> {
}

// In the Service
public List<Mold> searchMolds(String name, MoldStatus status) {
    return moldRepository.findAll(Specification
        .where(MoldSpecs.hasName(name))
        .and(MoldSpecs.hasStatus(status)));
}
```

## 3. Best Practices

| Rule | Recommendation | Why? |
| :--- | :--- | :--- |
| **Read-Only Operations** | Use `@Transactional(readOnly = true)` | Optimizes performance and prevents accidental writes. |
| **Write Operations** | Use `@Transactional` | Ensures atomicity and data integrity. |
| **Soft Deletes** | Use `@SQLDelete` and `@Where` | Prevents permanent loss of historical data. |
| **Pagination** | Always use `Pageable` for list endpoints | Prevents memory exhaustion with large datasets. |

## 4. Common Pitfalls to Avoid

1.  **Executing Queries in Loops**: Never call `repository.findById()` inside a `for` loop. Use `findAllById(Iterable<ID> ids)` instead.
2.  **Ignoring Transaction Boundaries**: Ensure that multiple repository calls that must succeed or fail together are wrapped in a single `@Service` method marked `@Transactional`.
3.  **Over-fetching**: Don't fetch the entire entity if you only need one field. Use **Projections** for high-performance read-only views.
