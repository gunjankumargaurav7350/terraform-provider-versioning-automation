# Low-Level Design (LLD) — Terraform Provider Versioning Automation

## 1. Component & File Inventory
| File / Module | Responsibility & Implementation Details |
| :--- | :--- |
| `.terraform-version` | Pins CLI baseline (`1.14.7`) for `tfenv` / `tenv` / CI parity. |
| `terraform/versions.tf` | Enforces `required_version = ">= 1.6.0, < 2.0.0"`, `azurerm ~> 4.0`, and `random ~> 3.6`. |
| `terraform/.terraform.lock.hcl` | Committed SHA-256 lockfile covering `linux_amd64` and `windows_amd64` provider binaries. |
| `.github/dependabot.yml` | Weekly automated PRs for `/terraform` providers and `/` GitHub Actions. |
| `renovate.json` | Groups Terraform providers (`terraform-providers`), enables `automerge` for minor/patch updates, and schedules weekly lockfile maintenance. |
| `scripts/Validate-ProviderVersions.ps1` | Regex policy validator rejecting `*` or unbounded `>=` constraints and verifying multi-OS lockfile entries. |
| `scripts/update-lockfile.sh` | Regenerates `.terraform.lock.hcl` with `terraform providers lock -platform=linux_amd64 -platform=windows_amd64`. |

## 2. Detailed Execution Sequence (LLD)
```mermaid
sequenceDiagram
    autonumber
    participant DEV as Developer / Bot
    participant GH as GitHub Actions
    participant PS as Validate-ProviderVersions.ps1
    participant TF as Terraform CLI
    DEV->>GH: Open PR modifying versions.tf or lockfile
    GH->>PS: Parse terraform/versions.tf constraints
    PS->>PS: Assert required_version & ~> or bounded version
    PS->>PS: Verify linux_amd64 & windows_amd64 hashes in lockfile
    PS-->>GH: Exit 0 (Policy Compliant)
    GH->>TF: terraform fmt -check && init -backend=false && validate
    TF-->>GH: Configuration valid
```

## 3. Pipeline Stage Specification
| Stage | Tooling / Script | Failure / Gate Behavior |
| :--- | :--- | :--- |
| Stage 1 | Checkout & Setup TF 1.14.7 | Fails build immediately on non-zero exit code |
| Stage 2 | Provider Version Policy Gate | Fails build immediately on non-zero exit code |
| Stage 3 | TF fmt -check & init | Fails build immediately on non-zero exit code |
| Stage 4 | TF validate | Fails build immediately on non-zero exit code |
| Stage 5 | Cross-OS Lockfile Check | Fails build immediately on non-zero exit code |

## 4. Error Handling & Exit Codes
- `0` — Validation / policy check / execution succeeded cleanly.
- `1` — Configuration syntax error, missing required inputs, or policy threshold breach.
- `2` — Drift or operational alert condition detected (where applicable, e.g., `terraform plan -detailed-exitcode` or failed job audit).

## 5. Dual CI/CD Implementation Files
- **GitHub Actions:** `.github/workflows/provider-versioning.yml`
- **Azure DevOps Pipelines:** `azure-pipelines.yml`
