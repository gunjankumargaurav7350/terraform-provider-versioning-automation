# Low-Level Design — Terraform Provider Versioning Governance

## Parent Input Maps (`terraform/variables.tf`)
- `var.resource_groups`: `map(object({ location, tags }))`
- `var.storage_accounts`: `map(object({ resource_group_key, replication_type, container_names }))`

## Child Module Inventory (`terraform/modules/`)
| Child Module | Resources Provisioned | Key Outputs |
| :--- | :--- | :--- |
| `modules/resource_group` | `azurerm_resource_group` | `id`, `name`, `location` |
| `modules/storage_account` | `azurerm_storage_account`, `azurerm_storage_container` | `id`, `container_ids` |

## Execution & Provisioning Sequence
```mermaid
sequenceDiagram
    autonumber
    participant BOT as Dependabot / Renovate
    participant PS as Validate-ProviderVersions.ps1
    participant P as Parent & Child Modules
    BOT->>PS: Open PR updating versions.tf or lockfile
    PS->>P: Enforce ~> constraints & dual-OS hashes
    P-->>BOT: terraform fmt -check -recursive && validate
```
