# Terraform Provider Versioning Automation

Automated **Terraform & Provider Version Governance** combining pinned `~>` constraints, cross-platform `.terraform.lock.hcl`, **Dependabot**, **Renovate**, and CI/CD policy enforcement.

## How Provider Versioning Is Automated
1. **Constraint Pinning (`versions.tf`):** Every provider uses pessimistic constraints (`~> 4.0`, `~> 3.6`) and explicit `required_version`.
2. **Cross-Platform Lockfile (`.terraform.lock.hcl`):** Generated via `terraform providers lock -platform=linux_amd64 -platform=windows_amd64` so Windows developers and Linux CI runners share verified SHA-256 checksums.
3. **Automated PR Updates:**
   - **Dependabot** (`.github/dependabot.yml`) scans `/terraform` and GitHub Actions weekly.
   - **Renovate** (`renovate.json`) groups minor/patch Terraform provider updates and auto-validates lockfiles.
4. **CI/CD Policy Gate (`Validate-ProviderVersions.ps1`):** Fails any PR containing unpinned (`*`), unbounded (`>=` without upper limit), or missing `required_providers` versions.
