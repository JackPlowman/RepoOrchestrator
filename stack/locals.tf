locals {
  common_required_status_checks = [
    "Check Code Formatting with Prettier",
    "Check File Formats with EditorConfig Checker",
    "Check GitHub Actions with Actionlint",
    "Check GitHub Actions with zizmor",
    "Check Justfile Format",
    "Check Markdown Files with Markdownlint",
    "Check Markdown links",
    "Check Vulnerabilities, Secrets, Misconfigurations, and Licenses with Trivy",
    "Check YAML Files with Yamllint",
    "Check for Secrets with Gitleaks",
    "Check for Secrets with TruffleHog",
    "Check for Vulnerabilities with Grype",
    "Dependency Review",
    "Label Pull Request",
    "Pinact Check",
    "Run Prek pre-commit hook checks",
    "Validate Prek Git Hooks Configuration",
  ]
  common_code_scanning_tools = [
    "CodeQL",
    "Trivy",
    "gitleaks",
    "grype",
    "zizmor",
  ]
}
