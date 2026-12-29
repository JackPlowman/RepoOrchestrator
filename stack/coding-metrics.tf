resource "github_repository" "coding-metrics" {
  #checkov:skip=CKV_GIT_1
  #checkov:skip=CKV2_GIT_1
  name        = "coding-metrics"
  description = "A GitHub Action for tracking, analysing, and reporting coding metrics."
  visibility  = "public"

  # Repository Features
  has_issues   = true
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

  template {
    include_all_branches = false
    owner                = "JackPlowman"
    repository           = "repository-template"
  }
}

resource "github_repository_vulnerability_alerts" "coding-metrics" {
  repository = github_repository.coding-metrics.name
  enabled    = true
}

resource "github_repository_dependabot_security_updates" "coding-metrics" {
  repository = github_repository.coding-metrics.name
  enabled    = true
}

module "coding-metrics_default_branch_protection" {
  source = "../modules/default-branch-protection"

  repository_name = github_repository.coding-metrics.name
  required_status_checks = concat(
    [
      "Check Pull Request Title",
      "CodeQL Analysis (actions)",
      "CodeQL Analysis (go)",
      "Go Build",
      "Go Dependency Submission",
      "Go Test",
      "Run Go Dependency Vulnerability Checks",
      "Run Go Format and Lint Checks",
      "Test Action",
      "Verify Actions Lock",
    ],
    [for check in local.common_required_status_checks : check if check != "Pinact Check"]
  )
  required_code_scanning_tools = local.common_code_scanning_tools

  depends_on = [github_repository.coding-metrics]
}
