provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      environment                      = var.base.environment
      project                          = var.base.project
      deployment                       = "deployed with terraform"
      "cost-allocation:ApplicationId"  = var.base.application_id
      "cost-allocation:ComponentId"    = var.base.project
      "cost-allocation:BusinessUnitId" = var.base.business_unit
      "operations:Owner"               = var.base.owner_team
      "automation:EnvironmentId"       = var.base.environment
      "automation:DeploymentMethod"    = "terraform"
      "automation:DeploymenName"       = var.base.deployment_name
    }
  }
}

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "github" {
  owner = var.github_repositories_webhook.github_owner

  dynamic "app_auth" {
    for_each = (
      var.base.environment != "shared-services" &&
      var.github_repositories_webhook.github_app_id != null &&
      var.github_repositories_webhook.github_app_installation_id != null
    ) ? [1] : []

    content {
      id              = var.github_repositories_webhook.github_app_id
      installation_id = var.github_repositories_webhook.github_app_installation_id
      pem_file        = local.github_pem_file
    }
  }
}