# High-Level Design — Terraform Provider Versioning Governance

## Overview
Pessimistic constraint pinning (`~>`), cross-OS lockfiles (`linux_amd64` + `windows_amd64`), Dependabot/Renovate, and Parent-Child `for_each` module validation.

## Parent & Child Module Architecture
The root `terraform/` directory acts strictly as the **Parent (Composition) Layer**, iterating over typed `map(object(...))` input variables using `for_each` to invoke focused **Child Modules** under `terraform/modules/`.

```mermaid
flowchart LR
    P["Parent Module (terraform/)"] -->|"for_each = var.resource_groups"| RG["Child: modules/resource_group"]
    P -->|"for_each = var.storage_accounts"| ST["Child: modules/storage_account"]
    BOT["Dependabot / Renovate"] --> GATE["Validate-ProviderVersions.ps1"]
```

## Why Parent/Child Modules with `for_each` + `map`?
1. **No Index-Shift Destruction:** Unlike `count`, removing a middle key from a `map(object(...))` only destroys that specific resource key without cascading replacements across sibling resources.
2. **Clear Ownership Boundaries:** Child modules own single-domain Azure resources and validation constraints, while the Parent layer wires cross-module dependencies (e.g., passing `module.resource_groups[each.value.rg_key].name` or `module.networks[each.value.vnet_key].subnet_ids`).
