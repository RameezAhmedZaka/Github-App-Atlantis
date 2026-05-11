variable "atlantis_secret" {
  type    = string
  default = ""
}

variable "vpc" {
  type = object({
    vpc_id = optional(string)
  })
  default = {}
}


variable "atlantis_ecs" {
  type = object({
    cluster_name                  = optional(string)
    capacity_providers            = optional(list(string))
    base                          = optional(number)
    weight                        = optional(number)
    capacity_provider             = optional(string)
    ecs_service_name              = optional(string)
    desired_count_service         = optional(number)
    launch_type                   = optional(string)
    assign_public_ip              = optional(bool)
    container_name                = optional(string)
    container_port                = optional(number)
    backend_task_family           = optional(string)
    network_mode                  = optional(string)
    requires_compatibilities      = optional(list(string))
    cpu                           = optional(number)
    memory                        = optional(number)
    operating_system_family       = optional(string)
    cpu_architecture              = optional(string)
    container_cpu                 = optional(number)
    container_memory              = optional(number)
    container_essential           = optional(bool)
    command                       = optional(list(string))
    containerPort                 = optional(number)
    hostPort                      = optional(number)
    log_driver                    = optional(string)
    log_stream_prefix             = optional(string)
    backend_cloudwatch_group_name = optional(string)
    log_retention                 = optional(number)
    backend_service_sg            = optional(string)
    backend_sg_description        = optional(string)
    protocol                      = optional(string)
    from_port                     = optional(number)
    to_port                       = optional(number)
    cidr_blocks                   = optional(list(string))
    backend_task_role_name        = optional(string)
    backend_execution_role_name   = optional(string)
    region                        = optional(string)
    image                         = optional(string)
    github_webhook_secret         = optional(string)
    egress_protocol               = optional(string)
    egress_from_port              = optional(number)
    egress_to_port                = optional(number)
    egress_cidr_blocks            = optional(list(string))
    role_version                  = optional(string)
    action                        = optional(list(string))
    secret_policy_name            = optional(string)
    s3_policy_name                = optional(string)
    assume_policy_name            = optional(string)
    repo_config_file              = optional(string)
    execution_role_policies       = optional(list(string))
    s3_actions                    = optional(list(string))
    assume_role_resources         = optional(list(string))
    environment_variables = optional(list(object({
      name  = optional(string)
      value = optional(string)
    })))
  })
  default = {}
}
variable "github_repositories_webhook" {
  type = object({
    github_owner               = optional(string)
    github_app_id              = optional(string)
    github_app_installation_id = optional(string)
    create                     = optional(bool)
    repositories               = optional(list(string))
    insecure_ssl               = optional(bool)
    content_type               = optional(string)
    events                     = optional(list(string))
    atlantis_secret            = optional(string)
    enabled                    = optional(bool)
  })
  default = {}
}
variable "lb" {
  type = object({
    lb_name            = optional(string)
    internal           = optional(bool)
    load_balancer_type = optional(string)
    target_group_name  = optional(string)
    port               = optional(number)
    protocol           = optional(string)
    target_type        = optional(string)
    listener_port      = optional(number)
    listener_protocol  = optional(string)
    lb_sg_name         = optional(string)
    sg_protocol        = optional(string)
    from_port          = optional(number)
    to_port            = optional(number)
    path               = optional(string)
    matcher            = optional(string)
    timeout            = optional(number)
    healthy_threshold  = optional(number)
    unhealthy_threshold= optional(number)
    interval           = optional(number)
    egress_protocol    = optional(string)
    egress_from_port   = optional(number)
    egress_to_port     = optional(number)
    egress_cidr_blocks = optional(list(string))
    type               = optional(string)
  })
  default = {}
}

variable "atlantis_api_gateway" {
  type = object({
    github_ip_ranges          = optional(list(string))
    api_name                  = optional(string)
    custom_domain             = optional(string)
    domain                    = optional(string)
    stage_name                = optional(string)
    route_key                 = optional(string)
    route_type                = optional(string)
    lambda_integration_type   = optional(string)
    lambda_integration_method = optional(string)
    action                    = optional(string)
    statement_id              = optional(string)
    principal                 = optional(string)
    lambda_path_part          = optional(string)
    iam_role_name             = optional(string)
    policy_arn                = optional(string)
    ttl                       = optional(string)
    region                    = optional(string)
    validation_method         = optional(string)
    webhook_domain            = optional(string)
    days                      = optional(string)
    waf_name                  = optional(string)
    scope                     = optional(string)
    lambda_action             = optional(string)
    authorization             = optional(string)
    role_version              = optional(string)
    requestId                 = optional(string)
    effect                    = optional(string)
    service                   = optional(string)
    ip_address_version        = optional(string)
  })

  default = {}
}

variable "lambda_authorizer" {
  type = object({
    lambda_name           = optional(string)
    handler               = optional(string)
    runtime               = optional(string)
    timeout               = optional(number)
    function_handler      = optional(string)
    sg_name               = optional(string)
    egress_protocol       = optional(string)
    egress_from_port      = optional(number)
    egress_to_port        = optional(number)
    egress_cidr_blocks    = optional(list(string))
    policy_arn            = optional(string)
    vpc_policy_arn        = optional(string)
    role_version          = optional(string)
    action                = optional(string)
    effect                = optional(string)
  })
  default = {}
}

variable "base" {
  type = object({
    project                   = optional(string)
    environment               = optional(string)
    owner_team                = optional(string)
    business_unit             = optional(string)
    deployment_name           = optional(string)
    application_id            = optional(string)
    sharedservices_account_id = optional(string)
    prod_account_id           = optional(string)
    stage_account_id          = optional(string)
  })
  default = {}
}

variable "shared_services_account" {
  type = object({
    shared_services_account_id = optional(string)
    shared_services_role_name  = optional(string)
  })
  default = {}
}

variable "role" {
  type = object({
    terraform_role_name      = optional(string)
    sharedservices_role_name = optional(string)
  })
  default = {}
}

variable "policy" {
  type = object({
    policy_name = optional(string)
    path        = optional(string)
    description = optional(string)
  })
  default = {}
}