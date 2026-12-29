# RepoOrchestrator — AI Agent Instructions

## Project Overview

Infrastructure-as-Code repository managing JackPlowman's GitHub repositories, security settings, and branch protection rulesets using **OpenTofu `1.13.13`** and the **`integrations/github` `6.13.0`** provider.

## Repository Layout & Patterns

- `stack/terraform.tf`: pins OpenTofu `1.13.13` and `integrations/github` `6.13.0`, and stores local state at `../../RepoOrchestratorState/terraform.tfstate` (an external sibling repository; assume it exists locally when running `plan`/`apply`, and never commit state files here).
- `stack/variables.tf`: defines sensitive `var.GITHUB_TOKEN` for `provider "github"`. Export `TF_VAR_GITHUB_TOKEN` (not bare `GITHUB_TOKEN`) with repo/org admin permissions before running `tofu plan` or `tofu apply`.
- `stack/locals.tf`: defines `local.common_required_status_checks` (17 shared CI and PR checks) and `local.common_code_scanning_tools` (`CodeQL`, `Trivy`, `gitleaks`, `grype`, `zizmor`).
- `stack/*.tf`: one file per managed repository, covering both active and archived repositories. Do not delete `.tf` files for archived repos unless intentionally removing them from OpenTofu state.
- **Standard repository definition** in each `stack/<repo>.tf`:
  1. `resource "github_repository"`: squash-only merges (`allow_merge_commit = false`, `allow_rebase_merge = false`, `allow_auto_merge = true`, `allow_update_branch = true`, `delete_branch_on_merge = true`), `web_commit_signoff_required = true`, `secret_scanning` and `secret_scanning_push_protection` enabled, and intentional `#checkov:skip=CKV_GIT_1` / `#checkov:skip=CKV2_GIT_1` annotations.
  2. `resource "github_repository_vulnerability_alerts"`: enabled.
  3. `resource "github_repository_dependabot_security_updates"`: enabled.
  4. `module "<repo>_default_branch_protection"`: calls `../modules/default-branch-protection`, concatenating repo-specific status checks onto `local.common_required_status_checks` and passing `local.common_code_scanning_tools`.
  - Optional: `resource "github_repository_pages"` (for example, `build_type = "workflow"` for GitHub Pages repos) and `template` blocks where relevant.
- `modules/default-branch-protection/`: reusable module (`rules.tf`, `variables.tf`, `version.tf`) configuring a `github_repository_ruleset` targeting `~DEFAULT_BRANCH` with:
  - `required_linear_history = true`, `required_signatures = true`, `deletion = true`, `non_fast_forward = true`
  - `strict_required_status_checks_policy = true`, GitHub Actions `integration_id = 15368`
  - `dismiss_stale_reviews_on_push = true`, `required_review_thread_resolution = true`, `required_approving_review_count = 0`
  - Code scanning alert thresholds set to `"all"`
  - Adjust inputs in `stack/*.tf` rather than adding repo-specific exceptions inside the module.
- `.tflint.hcl`: TFLint configuration enabling `call_module_type = "all"`, `terraform_required_providers`, `terraform_required_version`, and `terraform_unused_declarations`.

## Commands & Workflows

Run all commands from the repository root using `just` (`Justfile` is the source of truth).

### OpenTofu & IaC Checks

```bash
export TF_VAR_GITHUB_TOKEN="<token-with-repo-admin-access>"

just tofu-init       # cd stack && tofu init
just tofu-plan       # Uses tofu_parallelism env var (default: 30)
just tofu-apply      # Uses tofu_parallelism env var (default: 30)
just tofu-validate   # Validate configuration in stack/
just tofu-fmt        # Format Terraform/OpenTofu files recursively
just tofu-fmt-check  # Check Terraform/OpenTofu formatting
just tflint-init     # Initialize TFLint plugins
just tflint-check    # Run TFLint against stack/
just checkov-scan    # Run Checkov Terraform security audit
```

### Repo-Wide Checks

```bash
just prettier-check       # Check formatting across the repo
just prettier-format      # Format files with Prettier
just format               # Format Justfile
just format-check         # Check Justfile formatting
just editorconfig-check   # Validate .editorconfig compliance
just gitleaks-detect      # Secret scanning
just actionlint-check     # GitHub Actions syntax/lint checks
just zizmor-check         # GitHub Actions security audit (--persona=auditor)
just prek-check           # Validate .pre-commit-config.yaml
just actions-lock-check   # Verify .github/workflows/actions.lock
just install-git-hooks    # Install git hooks via prek
just update               # Relock actions and update prek hooks
```

## CI, Workflows & Conventions

- **Self-contained workflows:** Workflows in `.github/workflows/` (`code-checks.yml`, `pull-request-tasks.yml`, `sync-labels.yml`, `clean-caches.yml`, `verify-actions-lock.yml`) are inlined directly in this repository—do not assume external reusable workflows.
- **Action pinning:** SHA-pin every GitHub Action and Docker image with version comments, and keep `.github/workflows/actions.lock` in sync (`just actions-lock-check`).
- **Required CI checks:** Repo-specific required checks are `Checkov Scan`, `CodeQL Analysis (actions) / Analyse code`, `TFLint Scan`, and `Tofu Validate`, plus every check in `local.common_required_status_checks`.
- **New repositories:** Copy an existing `stack/<repo>.tf` file and keep `github_repository`, vulnerability alerts, Dependabot security updates, and the `default-branch-protection` module together. Only append repo-specific checks in `concat([...], local.common_required_status_checks)`.
- **Checkov skips:** Preserve existing `#checkov:skip=...` annotations that account for upstream GitHub provider limitations unless the underlying issue is resolved.
- **Version alignment:** When bumping OpenTofu, keep `required_version` in `stack/terraform.tf`, `modules/default-branch-protection/version.tf`, and `tofu_version` in `.github/workflows/code-checks.yml` aligned.
- **Repository hygiene:** Use LF (`\n`) line endings with a single trailing newline, signed commits, and squash-merge PRs.
