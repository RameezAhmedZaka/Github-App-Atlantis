data "aws_secretsmanager_secret_version" "github_app" {
  count     = var.atlantis_secret != null && var.atlantis_secret != "" ? 1 : 0
  secret_id = var.atlantis_secret
}

locals {
  repo_config_json = try(
    jsonencode(yamldecode(file(var.atlantis_ecs.repo_config_file))),
    "{}"
  )
  github_app_secret     = length(data.aws_secretsmanager_secret_version.github_app) > 0 ? jsondecode(data.aws_secretsmanager_secret_version.github_app[0].secret_string) : {}
  github_webhook_secret = try(local.github_app_secret.webhook_secret, "")
  github_pem_file       = try(base64decode(local.github_app_secret.key_base64), "")
}
