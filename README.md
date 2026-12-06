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
    ├── modules/              # Child modules (called via for_each + map)
    │   ├── resource_group/
    │   └── storage_account/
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
    LOCK --> VAL["terraform fmt -check -recursive & validate"]
```

## Step-by-Step Execution Guide

### Prerequisites
- **Terraform** matching [.terraform-version](./.terraform-version)
- **PowerShell** `7+` / `5.1` (or **Bash** `4+`)
- **Azure CLI** (`az`) if applying infrastructure live

### Execution Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/gunjankumargaurav7350/terraform-provider-versioning-automation.git
   cd terraform-provider-versioning-automation
   ```

2. **Inspect pinned provider constraints & Dependabot/Renovate rules**
   - Review [terraform/versions.tf](./terraform/versions.tf) for pessimistic constraints (`~> 4.0`, `~> 3.6`).
   - Review [.github/dependabot.yml](./.github/dependabot.yml) and [renovate.json](./renovate.json).

3. **Validate formatting, Parent/Child modules, and version constraints**
   ```powershell
   terraform -chdir=terraform fmt -check -recursive
   terraform -chdir=terraform init -backend=false
   terraform -chdir=terraform validate
   ./scripts/Validate-ProviderVersions.ps1 -VersionsFile "./terraform/versions.tf" -LockFile "./terraform/.terraform.lock.hcl"
   ```

4. **Refresh multi-platform checksums in `.terraform.lock.hcl`**
   Whenever updating a provider constraint:
   ```bash
   terraform -chdir=terraform providers lock -platform=linux_amd64 -platform=windows_amd64
   ```
   *(Or on Linux/macOS: `bash scripts/update-lockfile.sh`)*

5. **Deploy sample Parent/Child stack to Azure (optional Live apply)**
   ```bash
   az login
   terraform -chdir=terraform plan -out=tfplan
   terraform -chdir=terraform apply tfplan
   ```

6. **Run in CI/CD**
   - [.github/workflows/provider-versioning.yml](./.github/workflows/provider-versioning.yml) validates constraints and multi-OS hashes on every Dependabot/Renovate PR; [azure-pipelines.yml](./azure-pipelines.yml) mirrors this check in Azure DevOps.

7. **Teardown (if applied)**
   ```bash
   terraform -chdir=terraform destroy
   ```

### Module Layout

`terraform/` acts as the **Parent module**, wiring `map(object(...))` inputs via `for_each` to child modules under `terraform/modules/` (`resource_group`, `storage_account`).

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
