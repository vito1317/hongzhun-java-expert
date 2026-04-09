---
name: hongzhun-api-spec
description: "Standardized API response formats and error mapping rules for the Hongzhun project."
---

# 🌐 Hongzhun API Specification

All API responses must follow a consistent structure to ensure predictable integration for frontend (Vue.js) and mobile clients.

## 1. Standard Response Structure

Every successful or failed request must return a JSON object with the following fields:

| Field | Type | Description |
| :--- | :--- | :--- |
| `code` | `int` | Application-specific status code (e.g., 200 for success, 400 for business error). |
| `message` | `string` | A human-readable description of the result or error. |
| `data` | `T` | The actual payload (can be a single object, a list, or `null`). |

### Success Example (Single Object)
```json
{
  "code": 200,
  "message": "Success",
  "data": {
    "id": 123,
    "name": "Mold-A1",
    "status": "ACTIVE"
  }
}
```

### Success Example (List)
```json
{
  "code": 200,
  "message": "Success",
  "data": [
    { "id": 1, "name": "Mold-A1" },
    { "id": 2, "name": "Mold-A2" }
  ]
}
```

## 2. Error Handling & Status Codes

We distinguish between **HTTP Transport Errors** and **Business Logic Errors**.

### A. Business Logic Errors (Application Level)
These occur when a request is valid but violates business rules (e.g., "Insufficient stock", "Invalid status transition").
- **HTTP Status**: `200 OK` (or `400 Bad Request` depending on strictness, but `200` with a custom error code is the Hongzhun standard for controlled business failures).
- **`code`**: A specific integer representing the error type (e.g., `4001` for `INSUFFICIENT_FUNDS`).

**Example:**
```json
{
  "code": 4001,
  "message": "The mold status cannot be changed from 'REPAIRING' to 'ACTIVE' directly.",
  "data": null
}
```

### B. System/Transport Errors (Infrastructure Level)
These occur when something is fundamentally wrong (e.g., Database down, Authentication failed).
- **HTTP Status**: `401 Unauthorized`, `403 Forbidden`, `500 Internal Server Error`.
- **`code`**: Standard HTTP error codes.

## 3. Error Code Mapping Table (Examples)

| Error Code | Type | Description |
| :--- | :--- | :--- |
| `200` | `SUCCESS` | Operation completed successfully. |
| `4000` | `VALIDATION_ERROR` | Input data failed validation. |
| `4001` | `WORKFLOW_VIOLATION` | Invalid state transition in business logic. |
| `4002` | `PERMISSION_DENIED` | User does not have permission for this specific action. |
| `4003` | `RESOURCE_NOT_FOUND` | The requested entity does not exist. |
| `5000` | `SYSTEM_ERROR` | An unexpected internal exception occurred. |

## 4. Implementation Guidelines (Java)

1.  **Global Exception Handler**: Use `@RestControllerAdvice` to catch `HongzhunBusinessException` and map it to the `ApiResponse` structure.
2.  **Validation**: Use `@Valid` on `@RequestBody` to trigger `MethodArgumentNotValidException`, which should be caught and returned as a `4000` code.
3.  **Consistency**: Never return a raw String or a Map; always wrap the result in `ApiResponse<T>`.
