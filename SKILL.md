---
name: hongzhun-java-expert
description: "Advanced development engine for Java-based enterprise applications, specifically engineered for the Hongzhun Mold Maintenance Project. This skill provides deep domain expertise in Spring Boot, JPA, and enterprise design patterns, enforcing strict adherence to Hongzhun-specific API standards, database schemas, and business workflows."
---

# ☕ Java + Spring Boot Expert (Hongzhun Project Engine)

This is a **Development Engine** for the Java ecosystem. It provides the reasoning logic, Standard Operating Procedures (SOPs), and deep domain knowledge required to build production-ready, enterprise-grade backend services for the Hongzhun Mold Maintenance Project.

## 🧠 Reasoning & Decision Logic (The "Brain")

When a user provides a task, this skill must follow this cognitive process:

1.  **Context Identification**: 
    - Is the task **Core Domain (Entity/Logic)**, **API/Controller (Exposure)**, or **Infrastructure (Persistence/Security)**?
    - Which business domain does it belong to? (Maintenance, Repair, User Management, or Inventory?)

2.  **Requirement Mapping**:
    - **If API/Web**: Consult `references/hongzhun-api-spec.md` (for JSON response format) AND `references/hongzhun-dto-standards.md` (for Data Transfer Object patterns).
    - **If Domain/Service**: Consult `references/hongzhun-data-model.md` (for JPA entity definitions) AND `references/hongzhun-workflow.md` (for business state machine logic).
    - **If Persistence**: Consult `references/hongzhun-repository-patterns.md` (for Spring Data JPA usage).

3.  **Constraint Validation**:
    - Does the response follow the `ApiResponse<T>` wrapper pattern?
    - Are business rules encapsulated in `@Service` classes rather than `@Controller`?
    - Is exception handling centralized via `@RestControllerAdvice`?

## 📋 Standard Operating Procedures (SOPs)

### SOP-01: Implementing a New Business Service (Backend)
**Goal**: Implement a new service layer that adheres to Hongzhun enterprise standards.
1.  **Entity Definition**: Review `references/hongzhun-data-model.md` to define JPA `@Entity` classes.
2.  **Repository Creation**: Create a Spring Data JPA interface extending `JpaRepository`.
3.  **Service Implementation**: 
    - Implement logic in a `@Service` class.
    - Use `@Transactional` for atomic business operations.
    - Enforce business rules (e.g., status transitions) via `hongzhun-workflow.md`.
4.  **DTO Mapping**: Use MapStruct or manual mappers to convert Entities to DTOs (refer to `references/hongzhun-dto-standards.md`).
5.  **Exception Handling**: Throw custom business exceptions (e.g., `HongzhunBusinessException`) that the global handler can catch.

### SOP-02: Creating a RESTful API Endpoint
**Goal**: Build a standardized API endpoint.
1.  **Controller Design**: Use `@RestController` and `@RequestMapping`.
2.  **Request Validation**: Use `jakarta.validation` annotations (e.g., `@NotNull`, `@Size`) on incoming DTOs.
3.  **Service Delegation**: The Controller must only handle request parsing and call the Service layer.
4.  **Response Wrapping**: Always return the standardized `ApiResponse<T>` structure.
5.  **Documentation**: Ensure endpoints are annotated for Swagger/OpenAPI if required.

### SOP-03: Implementing a Business Workflow
**Goal**: Implement a multi-step process (e.g., Mold Check $\rightarrow$ Approval $\rightarrow$ Maintenance).
1.  **State Machine Analysis**: Refer to `references/hongzhun-workflow.md` to identify valid state transitions.
2.  **Audit Logging**: Ensure all state changes are recorded in the `audit_log` table via an Aspect or Service call.
3.  **Permission Check**: Use Spring Security (`@PreAuthorize`) to ensure the user has the correct role.

## 📚 Reference Knowledge Base

| Category | File Path | Purpose |
| :--- | :--- | :--- |
| **API Standards** | `references/hongzhun-api-spec.md` | JSON response structure and error mapping. |
| **Data Models** | `references/hongzhun-data-model.md` | JPA Entity definitions and field types. |
| **Workflow Logic** | `references/hongzhun-workflow.md` | State machine transitions and business rules. |
| **DTO Standards** | `references/hongzhun-dto-standards.md` | Patterns for Request/Response Data Transfer Objects. |
| **Repository Patterns** | `references/hongzhun-repository-patterns.md` | Spring Data JPA and QueryDSL usage. |

## 🛠️ Implementation Templates

### [Template] Standard API Response (Java)
```java
@Getter
@Builder
@AllArgsConstructor
public class ApiResponse<T> {
    private int code;
    private String message;
    private T data;

    public static <T> ApiResponse<T> success(T data) {
        return ApiResponse.<T>builder()
                .code(200)
                .message("Success")
                .data(data)
                .build();
    }
}
```

### [Template] Standard Service Method
```java
@Service
@RequiredArgsConstructor
@Slf4j
public class MoldService {
    private final MoldRepository moldRepository;

    @Transactional
    public MoldResponseDTO updateStatus(Long id, StatusUpdateRequest request) {
        log.info("Updating mold status for ID: {}", id);
        // 1. Fetch
        // 2. Validate Workflow
        // 3. Update
        // 4. Return DTO
    }
}
```
