# High-Level Design (HLD) — Terraform Provider Versioning Automation

## 1. Objective & Scope
Eliminate unexpected breaking provider upgrades across local Windows/Linux workstations and CI/CD pipelines through pinned constraints, cross-platform lockfiles, Dependabot/Renovate PRs, and policy gates.

## 2. Architecture & Flow Diagram
<p align="center">
  <img src="./architecture-pipeline-flow.svg" alt="Terraform Provider Versioning Automation HLD &amp; Pipeline Flow" width="100%" />
</p>

```mermaid
flowchart LR
    REG["Terraform Registry"] --> BOT["Dependabot & Renovate Bots"]
    BOT --> PR["Automated Provider Bump PR"]
    PR --> GATE["CI Policy Gate: Validate-ProviderVersions.ps1"]
    GATE --> LOCK["Verify .terraform.lock.hcl (linux_amd64 & windows_amd64)"]
    LOCK --> VAL["terraform fmt -check & validate"]
    VAL --> MERGE["Safe Merge to main"]
```

## 3. Actors & System Components
- **Platform Engineer**
- **Dependabot & Renovate Bots**
- **Terraform Registry**
- **CI/CD Policy Gate**

## 4. Security, Identity & Trust Boundaries
- All providers must use pessimistic (`~>`) or bounded (`>=, <`) constraints; wildcard (`*`) or unbounded `>=` versions fail CI.
- `.terraform.lock.hcl` is committed to Git with SHA-256 checksums for both `linux_amd64` and `windows_amd64`.
- Automated minor/patch PRs only merge after passing `Validate-ProviderVersions.ps1` and `terraform validate`.

## 5. CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR / Dependabot"] --> P1["Step 1: Validate-ProviderVersions.ps1"]
    P1 --> P2["Step 2: bash -n scripts/update-lockfile.sh"]
    P2 --> P3["Step 3: terraform fmt -check"]
    P3 --> P4["Step 4: terraform init -backend=false && validate"]
```

## 6. Non-Functional Requirements & Reliability
- **Idempotency:** All Terraform modules and dry-run/validation scripts can be re-executed safely without side effects.
- **Auditability:** Every CI/CD execution logs exit codes, diff summaries, and policy checks in GitHub Actions (`.github/workflows/provider-versioning.yml`) and Azure DevOps (`azure-pipelines.yml`).
- **Portability:** Validated across Linux CI runners (`ubuntu-latest`) and Windows workstations (`PowerShell` + `Git Bash`).
