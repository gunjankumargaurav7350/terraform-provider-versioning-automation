# Low-Level Design — Terraform Provider Versioning

## Component Details
| Component | Details |
| :--- | :--- |
| `.terraform-version` | Pins CLI version `1.14.7` |
| `terraform/versions.tf` | Declares `required_version` and `azurerm ~> 4.0`, `random ~> 3.6` |
| `terraform/.terraform.lock.hcl` | Stores SHA-256 provider checksums for `linux_amd64` and `windows_amd64` |
| `.github/dependabot.yml` | Weekly Monday schedule for `terraform` (`/terraform`) and `github-actions` (`/`) |
| `renovate.json` | `terraform-providers` group rule with `automerge: true` on `minor`/`patch` |
| `scripts/Validate-ProviderVersions.ps1` | Validates `required_version`, `required_providers`, rejects `*` and unbounded `>=`, and checks lockfile platform hashes |
| `scripts/update-lockfile.sh` | Executes `terraform providers lock -platform=linux_amd64 -platform=windows_amd64` |

## Validation Sequence
```mermaid
sequenceDiagram
    autonumber
    participant PR as Pull Request / Bot
    participant CI as provider-versioning.yml
    participant PS as Validate-ProviderVersions.ps1
    participant TF as Terraform CLI
    PR->>CI: Trigger on push/PR to main
    CI->>PS: Check terraform/versions.tf & .terraform.lock.hcl
    PS-->>CI: Constraints bounded + platform hashes present
    CI->>TF: bash -n update-lockfile.sh && fmt -check && init -backend=false && validate
    TF-->>CI: Pass
```
