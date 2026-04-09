---
name: hongzhun-workflow
description: "Defines the business state machine and valid transitions for Hongzhun project workflows."
---

# 🔄 Hongzhun Workflow & State Machine

This document defines the valid state transitions for the core business processes in the Hongzhun project. All transitions must be validated in the `@Service` layer.

## 1. Mold Lifecycle Workflow

The `Mold` entity moves through various states. A transition is only valid if it follows the defined paths below.

### State Machine: `MoldStatus`

| Current State | Trigger Action | Next State | Allowed Role |
| :--- | :--- | :--- | :--- |
| `ACTIVE` | Report Issue | `REPAIRING` | Technician / Operator |
| `REPAIRING` | Complete Repair | `ACTIVE` | Technician / Supervisor |
| `REPAIRING` | Decommission | `SCRAPPED` | Supervisor |
| `ACTIVE` | Set Inactive | `INACTIVE` | Supervisor |
| `INACTIVE` | Reactivate | `ACTIVE` | Supervisor |
| `ANY` | Permanent Disposal | `SCRAPPED` | Admin |

## 2. Maintenance Process Workflow

The `MaintenanceRecord` tracks the lifecycle of a specific repair task.

### State Machine: `MaintenanceStatus`

| Current State | Trigger Action | Next State | Description |
| :--- | :--- | :--- | :--- |
| `PENDING` | Start Work | `IN_PROGRESS` | Technician begins the task. |
| `IN_PROGRESS` | Finish Work | `COMPLETED` | Task is finished and verified. |
| `IN_PROGRESS` | Abort/Cancel | `PENDING` | Task interrupted (requires re-evaluation). |

## 3. Workflow Validation Logic (Implementation Guide)

When implementing transitions in the `Service` layer, follow this pattern:

```java
public void transitionMoldStatus(Long moldId, MoldStatus newStatus) {
    Mold mold = moldRepository.findById(moldId)
            .orElseThrow(() -> new HongzhunBusinessException(ErrorCode.RESOURCE_NOT_FOUND));

    MoldStatus currentStatus = mold.getStatus();

    // 1. Validate Transition
    if (!isValidTransition(currentStatus, newStatus)) {
        throw new HongzhunBusinessException(
            ErrorCode.WORKFLOW_VIOLATION, 
            "Cannot transition from " + currentStatus + " to " + newStatus
        );
    }

    // 2. Apply Change
    mold.setStatus(newStatus);
    moldRepository.save(mold);
    
    // 3. Trigger Side Effects (e.g., Audit Log, Notification)
    auditService.logChange(moldId, currentStatus, newStatus);
}

private boolean isValidTransition(MoldStatus from, MoldStatus to) {
    // Logic implementing the table in Section 1
}
```

## 4. Error Codes for Workflow

| Error Code | Message | Trigger |
| :--- | :--- | :--- |
| `4001` | `Invalid state transition.` | Attempting an unmapped state change. |
| `4002` | `Insufficient permissions for this transition.` | User role does not match the 'Allowed Role' in the workflow. |
