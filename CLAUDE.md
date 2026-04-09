# CLAUDE.md - Hongzhun Java Expert

## Project Context
This project follows the Hongzhun enterprise architecture for the Mold Maintenance system, implemented using **Java 17/21**, **Spring Boot 3.x**, and **Spring Data JPA**.

## Tech Stack
- **Language**: Java
- **Framework**: Spring Boot 3.x
- **Persistence**: Spring Data JPA, Hibernate
- **API**: REST (JSON)
- **Validation**: Jakarta Bean Validation
- **Mapping**: MapStruct / ModelMapper
- **Documentation**: SpringDoc OpenAPI (Swagger)

## Coding Standards

### 1. Layered Architecture
Strict adherence to the following layers:
- **Web/Controller Layer**: `@RestController`. Handles HTTP requests, input validation, and mapping to DTOs. **No business logic here.**
- **Service Layer**: `@Service`. Contains all business logic, transaction management (`@Transactional`), and workflow orchestration.
- **Repository Layer**: `@Repository`. Interfaces extending `JpaRepository` for database access.
- **Domain/Entity Layer**: `@Entity`. Represents the database schema.
- **DTO Layer**: Plain Java objects (Records or POJOs) for data transfer between layers.

### 2. Naming Conventions
- **Classes**: `PascalCase` (e.g., `MoldService`, `UserRequestDTO`).
- **Methods/Variables**: `camelCase` (e.g., `findById`, `userEmail`).
- **Constants**: `UPPER_SNAKE_CASE` (e.g., `MAX_RETRY_COUNT`).
- **Packages**: `lowercase.dot.separated` (e.g., `com.hongzhun.mold.service`).

### 3. Error Handling
- Do **not** return raw exceptions to the client.
- Use a `@RestControllerAdvice` to catch exceptions globally.
- Throw custom business exceptions (e.g., `HongzhunBusinessException`) for expected business rule violations.
- All error responses must follow the standard `ApiResponse` format.

### 4. API Design
- Use appropriate HTTP methods: `GET` (read), `POST` (create), `PUT` (update), `DELETE` (remove), `PATCH` (partial update).
- Always use DTOs for request bodies and response bodies. Never expose `@Entity` directly via API.
- Standardize response structure: `{ "code": 200, "message": "...", "data": { ... } }`.

## Development Workflow
1.  **Define Entity**: Create/update the JPA `@Entity` and migration.
2.  **Define DTOs**: Create Request and Response DTOs.
3.  **Implement Repository**: Create the Spring Data JPA interface.
4.  **Implement Service**: Write business logic and workflow rules.
5.  **Implement Controller**: Expose the service via a REST endpoint.
6.  **Test**: Write JUnit 5 + Mockito tests for the Service layer.

## Common Commands
- `mvn clean install` - Build the project.
- `mvn test` - Run unit tests.
- `mvn spring-boot:run` - Run the application locally.
