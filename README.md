# Terraform Provider Versioning Automation

A practical setup for keeping Terraform CLI and provider versions predictable across Windows laptops and Linux CI/CD agents.

Without lockfiles and upper-bound constraints, a `terraform init` on Monday can pull a new major provider release and break pipelines mid-sprint. This repo locks down versions at three layers: HCL constraints, a dual-architecture `.terraform.lock.hcl`, and automated Dependabot/Renovate PRs gated by policy checks.

## Repository Layout

```text
.
├── .github/
│   ├── dependabot.yml
│   └── workflows/provider-versioning.yml
├── .terraform-version
├── azure-pipelines.yml
├── docs/
│   ├── HLD.md
│   ├── LLD.md
│   └── architecture-pipeline-flow.svg
├── renovate.json
├── scripts/
│   ├── Validate-ProviderVersions.ps1
│   └── update-lockfile.sh
└── terraform/
    ├── .terraform.lock.hcl
    ├── main.tf
    ├── outputs.tf
    ├── variables.tf
    └── versions.tf
```

## Architecture & Pipeline Flow

![Architecture & Pipeline Flow](./docs/architecture-pipeline-flow.svg)

```mermaid
flowchart LR
    REG["Terraform Registry"] --> BOT["Dependabot & Renovate"]
    BOT --> PR["Version Bump Pull Request"]
    PR --> GATE["Validate-ProviderVersions.ps1"]
    GATE --> LOCK["Verify linux_amd64 & windows_amd64 hashes"]
    LOCK --> VAL["terraform fmt -check & validate"]
```

## Running Locally

```powershell
# Run the provider constraint & lockfile policy check
./scripts/Validate-ProviderVersions.ps1

# Refresh cross-platform provider hashes after bumping versions.tf
bash ./scripts/update-lockfile.sh ./terraform
```

> **Note:** Always run `terraform providers lock -platform=linux_amd64 -platform=windows_amd64` when updating `versions.tf` on Windows so Linux CI runners do not fail with missing `h1:` checksum errors.

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
