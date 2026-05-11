data "aws_subnets" "private" {
  count = contains(["stage", "production"], var.base.environment) ? 0 : 1
  filter {
    name   = "vpc-id"
    values = [var.vpc.vpc_id]
  }
  tags = {
    Tier = "private"
  }
}
data "aws_subnets" "public" {
  count = contains(["stage", "production"], var.base.environment) ? 0 : 1

  filter {
    name   = "vpc-id"
    values = [var.vpc.vpc_id]
  }
  tags = {
    Tier = "public"
  }
}

module "lb" {
  count                        = contains(["stage", "production"], var.base.environment) ? 0 : 1
  source                       = "./modules/lb"
  lb_name                      = var.lb.lb_name
  internal                     = var.lb.internal
  load_balancer_type           = var.lb.load_balancer_type
  target_group_name            = var.lb.target_group_name
  port                         = var.lb.port
  protocol                     = var.lb.protocol
  vpc_id                       = var.vpc.vpc_id
  target_type                  = var.lb.target_type
  listener_port                = var.lb.listener_port
  listener_protocol            = var.lb.listener_protocol
  lb_sg_name                   = var.lb.lb_sg_name
  allowed_sg_id                = try(module.lambda_authorizer[0].lambda_sg, null)
  from_port                    = var.lb.from_port
  to_port                      = var.lb.to_port
  sg_protocol                  = var.lb.sg_protocol
  private_subnets              = try(data.aws_subnets.private[0].ids, [])
  path                         = var.lb.path
  matcher                      = var.lb.matcher
  timeout                      = var.lb.timeout
  healthy_threshold            = var.lb.healthy_threshold
  unhealthy_threshold          = var.lb.unhealthy_threshold
  interval                     = var.lb.interval
  egress_protocol              = var.lb.egress_protocol
  egress_from_port             = var.lb.egress_from_port
  egress_to_port               = var.lb.egress_to_port
  egress_cidr_blocks           = var.lb.egress_cidr_blocks
  type                          = var.lb.type
}
module "apigateway" {
  count                     = contains(["stage", "production"], var.base.environment) ? 0 : 1
  source                    = "./modules/apigateway"
  api_name                  = var.atlantis_api_gateway.api_name
  custom_domain             = var.atlantis_api_gateway.custom_domain
  domain                    = var.atlantis_api_gateway.domain
  validation_method         = var.atlantis_api_gateway.validation_method
  stage_name                = var.atlantis_api_gateway.stage_name
  route_key                 = var.atlantis_api_gateway.route_key
  route_type                = var.atlantis_api_gateway.route_type
  lambda_webhook_arn        = try(module.lambda_authorizer[0].webhook_invoke_arn, null)
  webhook_lambda_name       = try(module.lambda_authorizer[0].webhook_function_name, null)
  lambda_integration_type   = var.atlantis_api_gateway.lambda_integration_type
  lambda_integration_method = var.atlantis_api_gateway.lambda_integration_method
  principal                 = var.atlantis_api_gateway.principal
  action                    = var.atlantis_api_gateway.action
  statement_id              = var.atlantis_api_gateway.statement_id
  lambda_path_part          = var.atlantis_api_gateway.lambda_path_part
  iam_role_name             = var.atlantis_api_gateway.iam_role_name
  policy_arn                = var.atlantis_api_gateway.policy_arn
  ttl                       = var.atlantis_api_gateway.ttl
  region                    = var.atlantis_api_gateway.region
  lb_name                   = try(module.lb[0].lb_name, null)
  lb_zone_id                = try(module.lb[0].lb_zone_id, null)
  waf_name                  = var.atlantis_api_gateway.waf_name
  scope                     = var.atlantis_api_gateway.scope
  ip_address_version        = var.atlantis_api_gateway.ip_address_version
  github_ip_ranges          = var.atlantis_api_gateway.github_ip_ranges
  webhook_domain            = var.atlantis_api_gateway.webhook_domain
  days                      = var.atlantis_api_gateway.days
  authorization             = var.atlantis_api_gateway.authorization
  lambda_action             = var.atlantis_api_gateway.lambda_action
  role_version              = var.atlantis_api_gateway.role_version
  requestId                 = var.atlantis_api_gateway.requestId
  effect                    = var.atlantis_api_gateway.effect
  service                   = var.atlantis_api_gateway.service
}
module "github_webhook" {
  enabled                      = !contains(["stage", "production"], var.base.environment)
  source                       = "./modules/github-repository-webhook"
  github_owner                 = var.github_repositories_webhook.github_owner
  github_app_id                = var.github_repositories_webhook.github_app_id
  github_app_installation_id   = var.github_repositories_webhook.github_app_installation_id
  create                       = var.github_repositories_webhook.create
  repositories                 = var.github_repositories_webhook.repositories
  webhook_url                  = length(data.aws_secretsmanager_secret_version.github_app) > 0 ? module.apigateway[0].atlantis_url_webhook : ""
  content_type                 = var.github_repositories_webhook.content_type
  insecure_ssl                 = var.github_repositories_webhook.insecure_ssl
  events                       = var.github_repositories_webhook.events
  atlantis_secret              = contains(["stage", "production"], var.base.environment) ? null : var.github_repositories_webhook.atlantis_secret
}

module "backend" {
  count                         = contains(["stage", "production"], var.base.environment) ? 0 : 1
  source                        = "./modules/ecs"
  cluster_name                  = var.atlantis_ecs.cluster_name
  capacity_providers            = var.atlantis_ecs.capacity_providers
  base                          = var.atlantis_ecs.base
  weight                        = var.atlantis_ecs.weight
  capacity_provider             = var.atlantis_ecs.capacity_provider
  ecs_service_name              = var.atlantis_ecs.ecs_service_name
  desired_count_service         = var.atlantis_ecs.desired_count_service
  launch_type                   = var.atlantis_ecs.launch_type
  private_subnets               = try(data.aws_subnets.private[0].ids, [])
  assign_public_ip              = var.atlantis_ecs.assign_public_ip
  container_name                = var.atlantis_ecs.container_name
  container_port                = var.atlantis_ecs.container_port
  backend_target_group_arn      = try(module.lb[0].target_group_arn, null)
  backend_task_family           = var.atlantis_ecs.backend_task_family
  network_mode                  = var.atlantis_ecs.network_mode
  requires_compatibilities      = var.atlantis_ecs.requires_compatibilities
  cpu                           = var.atlantis_ecs.cpu
  memory                        = var.atlantis_ecs.memory
  operating_system_family       = var.atlantis_ecs.operating_system_family
  cpu_architecture              = var.atlantis_ecs.cpu_architecture
  container_cpu                 = var.atlantis_ecs.container_cpu
  container_memory              = var.atlantis_ecs.container_memory
  container_essential           = var.atlantis_ecs.container_essential
  command                       = var.atlantis_ecs.command
  containerPort                 = var.atlantis_ecs.containerPort
  hostPort                      = var.atlantis_ecs.hostPort
  log_driver                    = var.atlantis_ecs.log_driver
  region                        = var.atlantis_ecs.region
  log_stream_prefix             = var.atlantis_ecs.log_stream_prefix
  backend_cloudwatch_group_name = var.atlantis_ecs.backend_cloudwatch_group_name
  log_retention                 = var.atlantis_ecs.log_retention
  backend_service_sg            = var.atlantis_ecs.backend_service_sg
  backend_sg_description        = var.atlantis_ecs.backend_sg_description
  vpc_id                        = var.vpc.vpc_id
  protocol                      = var.atlantis_ecs.protocol
  from_port                     = var.atlantis_ecs.from_port
  to_port                       = var.atlantis_ecs.to_port
  cidr_blocks                   = var.atlantis_ecs.cidr_blocks
  backend_task_role_name        = var.atlantis_ecs.backend_task_role_name
  backend_execution_role_name   = var.atlantis_ecs.backend_execution_role_name
  image                         = var.atlantis_ecs.image
  repo_config_file              = var.atlantis_ecs.repo_config_file
  environment_variables         = var.atlantis_ecs.environment_variables
  atlantis_url                  = try(module.apigateway[0].atlantis_url_gui, null)
  atlantis_secret               = try(data.aws_secretsmanager_secret_version.github_app[0].arn, null)
  gh_app_id                     = var.github_repositories_webhook.github_app_id
  repo_config_json              = local.repo_config_json
  github_webhook_secret         = local.github_webhook_secret
  assume_policy_name            = var.atlantis_ecs.assume_policy_name
  assume_role_resources         = var.atlantis_ecs.assume_role_resources
  s3_policy_name                = var.atlantis_ecs.s3_policy_name
  s3_actions                    = var.atlantis_ecs.s3_actions
  action                        = var.atlantis_ecs.action
  secret_policy_name            = var.atlantis_ecs.secret_policy_name
  egress_protocol               = var.atlantis_ecs.egress_protocol
  egress_from_port              = var.atlantis_ecs.egress_from_port
  egress_to_port                = var.atlantis_ecs.egress_to_port
  egress_cidr_blocks            = var.atlantis_ecs.egress_cidr_blocks
  role_version                  = var.atlantis_ecs.role_version
  execution_role_policies       = var.atlantis_ecs.execution_role_policies
  environment                   = var.base.environment
  lb_sg                         = try(module.lb[0].lb_sg, null)
  }

module "lambda_authorizer" {
  count                         = contains(["stage", "production"], var.base.environment) ? 0 : 1
  source                        = "./modules/lambda"
  lambda_name                   = var.lambda_authorizer.lambda_name
  github_webhook_secret         = local.github_webhook_secret
  runtime                       = var.lambda_authorizer.runtime
  handler                       = var.lambda_authorizer.handler
  lb_name                       = try(module.lb[0].lb_name, null)
  vpc_id                        = var.vpc.vpc_id
  private_subnets               = try(data.aws_subnets.private[0].ids, [])
  sg_name                       = var.lambda_authorizer.sg_name
  timeout                       = var.lambda_authorizer.timeout
  egress_protocol               = var.lambda_authorizer.egress_protocol
  egress_from_port              = var.lambda_authorizer.egress_from_port
  egress_to_port                = var.lambda_authorizer.egress_to_port
  egress_cidr_blocks            = var.lambda_authorizer.egress_cidr_blocks
  policy_arn                    = var.lambda_authorizer.policy_arn
  vpc_policy_arn                = var.lambda_authorizer.vpc_policy_arn
  role_version                  = var.lambda_authorizer.role_version
  action                        = var.lambda_authorizer.action
  effect                        = var.lambda_authorizer.effect
  }

module "role" {
  count                     = contains(["production", "stage"], var.base.environment) ? 1 : 0
  source                    = "./modules/role"
  environment               = var.base.environment
  prod_account_id           = var.base.prod_account_id
  stage_account_id          = var.base.stage_account_id
  sharedservices_account_id = var.base.sharedservices_account_id
  sharedservices_role_name  = var.role.sharedservices_role_name
  terraform_role_name       = var.role.terraform_role_name
}

module "policy" {
  count               = contains(["production", "stage"], var.base.environment) ? 1 : 0
  source              = "./modules/policy"
  policy_name         = var.policy.policy_name
  path                = var.policy.path
  description         = var.policy.description
  terraform_role_name = module.role[0].terraform_role.name
  environment         = var.base.environment
}
