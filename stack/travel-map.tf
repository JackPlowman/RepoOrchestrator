resource "github_repository" "travel-map" {
  #checkov:skip=CKV_GIT_1
  #checkov:skip=CKV2_GIT_1
  name         = "travel-map"
  description  = "Travel Map is an interactive web application that visualises my global travel experiences."
  visibility   = "public"
  homepage_url = "https://jackplowman.github.io/travel-map/"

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

  template {
    include_all_branches = false
    owner                = "JackPlowman"
    repository           = "repository-template"
  }
}

resource "github_repository_vulnerability_alerts" "travel-map" {
  repository = github_repository.travel-map.name
  enabled    = true
}

resource "github_repository_pages" "travel-map" {
  repository = github_repository.travel-map.name
  build_type = "workflow"
}

resource "github_repository_dependabot_security_updates" "travel-map" {
  repository = github_repository.travel-map.name
  enabled    = true
}

module "travel-map_default_branch_protection" {
  source = "../modules/default-branch-protection"

  repository_name = github_repository.travel-map.name
  required_status_checks = concat([
    "CodeQL Analysis (actions)",
    "CodeQL Analysis (javascript)",
    "Run Integration Tests (chromium)",
    "Run Integration Tests (firefox)",
    "Run Integration Tests (webkit)",
    "Run JavaScript Format Checks",
    "Run JavaScript Lint Checks",
    "Run Python Tests Format Checks",
    "Run Python Tests Lint Checks",
    "Run Python Tests Lockfile Check",
    "Run Python Tests Type Checks",
    "ZAP Scan",
    ],
    local.common_required_status_checks
  )
  required_code_scanning_tools = ["zizmor", "CodeQL", "Grype"]

  depends_on = [github_repository.travel-map]
}
