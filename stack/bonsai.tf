resource "github_repository" "bonsai" {
  #checkov:skip=CKV_GIT_1
  #checkov:skip=CKV2_GIT_1
  name        = "bonsai"
  description = ""
  visibility  = "public"

  # Repository Features
  has_issues   = false
  has_projects = false

  # Pull Request settings
  allow_auto_merge            = true
  allow_merge_commit          = false
  allow_rebase_merge          = false
  allow_update_branch         = true
  delete_branch_on_merge      = true
  squash_merge_commit_message = "PR_BODY"
  squash_merge_commit_title   = "PR_TITLE"

  # Other settings
  web_commit_signoff_required = true

  # Security settings
  security_and_analysis {
    secret_scanning {
      status = "enabled"
    }
    secret_scanning_push_protection {
      status = "enabled"
    }
  }
}

resource "github_repository_vulnerability_alerts" "bonsai" {
  repository = github_repository.bonsai.name
  enabled    = true
}

resource "github_repository_dependabot_security_updates" "bonsai" {
  repository = github_repository.bonsai.name
  enabled    = true
}

module "bonsai_default_branch_protection" {
  source = "../modules/default-branch-protection"

  repository_name = github_repository.bonsai.name
  required_status_checks = [
    "Analyse code (actions)",
    "Analyse code (javascript-typescript)",
    "Analyse code (rust)",
    "Check Markdown links",
    "Check Vulnerabilities, Secrets, Misconfigurations, and Licenses with Trivy",
    "Check for Vulnerabilities with Grype",
    "Dependency Review",
    "Frontend Format, Lint, Typecheck, Unit, and E2E Tests",
    "Label Pull Request",
    "Run Prek pre-commit hook checks",
    "Rust Backend Format, Lint, and Tests",
    "Validate Prek Git Hooks Configuration",
    "Verify Actions Lock",
  ]
  required_code_scanning_tools = [
    "CodeQL",
    "Grype",
    "Trivy",
  ]

  depends_on = [github_repository.bonsai]
}
