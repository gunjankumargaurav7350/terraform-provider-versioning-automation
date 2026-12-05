# Terraform Provider Versioning Automation

Automated **Terraform & Provider Version Governance** combining pinned `~>` constraints, cross-platform `.terraform.lock.hcl`, **Dependabot**, **Renovate**, and CI/CD policy enforcement.

## How Provider Versioning Is Automated
1. **Constraint Pinning (`versions.tf`):** Every provider uses pessimistic constraints (`~> 4.0`, `~> 3.6`) and explicit `required_version`.
2. **Cross-Platform Lockfile (`.terraform.lock.hcl`):** Generated via `terraform providers lock -platform=linux_amd64 -platform=windows_amd64` so Windows developers and Linux CI runners share verified SHA-256 checksums.
3. **Automated PR Updates:**
   - **Dependabot** (`.github/dependabot.yml`) scans `/terraform` and GitHub Actions weekly.
   - **Renovate** (`renovate.json`) groups minor/patch Terraform provider updates and auto-validates lockfiles.
4. **CI/CD Policy Gate (`Validate-ProviderVersions.ps1`):** Fails any PR containing unpinned (`*`), unbounded (`>=` without upper limit), or missing `required_providers` versions.

---

## Architecture Documentation (HLD, LLD & Pipeline Design)

> Full specifications: [**High-Level Design (HLD)**](./docs/HLD.md) · [**Low-Level Design (LLD)**](./docs/LLD.md)

<p align="center">
  <img src="./docs/architecture-pipeline-flow.svg" alt="Terraform Provider Versioning Automation Architecture &amp; Pipeline Flow" width="100%" />
</p>

### High-Level Design (HLD)
Eliminate unexpected breaking provider upgrades across local Windows/Linux workstations and CI/CD pipelines through pinned constraints, cross-platform lockfiles, Dependabot/Renovate PRs, and policy gates.

```mermaid
flowchart LR
    REG["Terraform Registry"] --> BOT["Dependabot & Renovate Bots"]
    BOT --> PR["Automated Provider Bump PR"]
    PR --> GATE["CI Policy Gate: Validate-ProviderVersions.ps1"]
    GATE --> LOCK["Verify .terraform.lock.hcl (linux_amd64 & windows_amd64)"]
    LOCK --> VAL["terraform fmt -check & validate"]
    VAL --> MERGE["Safe Merge to main"]
```

### CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR / Dependabot"] --> P1["Step 1: Validate-ProviderVersions.ps1"]
    P1 --> P2["Step 2: bash -n scripts/update-lockfile.sh"]
    P2 --> P3["Step 3: terraform fmt -check"]
    P3 --> P4["Step 4: terraform init -backend=false && validate"]
```

### Low-Level Design (LLD)
| Component / File | Technical Responsibility |
| :--- | :--- |
| `.terraform-version` | Pins CLI baseline (`1.14.7`) for `tfenv` / `tenv` / CI parity. |
| `terraform/versions.tf` | Enforces `required_version = ">= 1.6.0, < 2.0.0"`, `azurerm ~> 4.0`, and `random ~> 3.6`. |
| `terraform/.terraform.lock.hcl` | Committed SHA-256 lockfile covering `linux_amd64` and `windows_amd64` provider binaries. |
| `.github/dependabot.yml` | Weekly automated PRs for `/terraform` providers and `/` GitHub Actions. |
| `renovate.json` | Groups Terraform providers (`terraform-providers`), enables `automerge` for minor/patch updates, and schedules weekly lockfile maintenance. |
| `scripts/Validate-ProviderVersions.ps1` | Regex policy validator rejecting `*` or unbounded `>=` constraints and verifying multi-OS lockfile entries. |
| `scripts/update-lockfile.sh` | Regenerates `.terraform.lock.hcl` with `terraform providers lock -platform=linux_amd64 -platform=windows_amd64`. |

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
