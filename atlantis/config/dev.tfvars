atlantis_secret = "/github/app/atlantis"

base = {
  project         = "atlantis"
  environment     = "sharedservices"
  owner_team      = "sre"
  business_unit   = "IT"
  deployment_name = "CICD/atlantis"
  application_id  = "atlantis"

}

vpc = {
   vpc_id = "vpc-0ca2a61cfee07c4e2"
}

atlantis_ecs = {
  cluster_name                  = "atlantis"
  capacity_providers            = ["FARGATE"]
  base                          = 1
  weight                        = 100
  capacity_provider             = "FARGATE"
  ecs_service_name              = "atlantis"
  desired_count_service         = 1
  launch_type                   = "FARGATE"
  assign_public_ip              = false
  container_name                = "atlantis"
  container_port                = 4141
  backend_task_family           = "atlantis"
  network_mode                  = "awsvpc"
  requires_compatibilities      = ["FARGATE"]
  cpu                           = 512
  memory                        = 1024
  operating_system_family       = "LINUX"
  cpu_architecture              = "X86_64"
  container_cpu                 = 512
  container_memory              = 1024
  container_essential           = true
  command                       = ["server", "--write-git-creds"]
  containerPort                 = 4141
  hostPort                      = 4141
  log_driver                    = "awslogs"
  log_stream_prefix             = "ecs"
  backend_cloudwatch_group_name = "/aws/ecs/atlantis"
  log_retention                 = 7
  backend_service_sg            = "atlantis-sg"
  backend_sg_description        = "Atlantis ECS security Group"
  protocol                      = "tcp"
  from_port                     = 4141
  to_port                       = 4141
  cidr_blocks                   = ["10.75.0.0/16"]
  backend_task_role_name        = "atlantis-task-role"
  backend_execution_role_name   = "atlantis-execution-role"
  region                        = "us-east-1"
  image                         = "ghcr.io/runatlantis/atlantis:v0.35.0"
  github_webhook_secret         = "/github/app/atlantis"
  egress_protocol               = "-1"
  egress_from_port              = 0
  egress_to_port                = 0
  egress_cidr_blocks            = ["0.0.0.0/0"]
  role_version                   = "2012-10-17"
  execution_role_policies = [
  "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy",
  "arn:aws:iam::aws:policy/AmazonECS_FullAccess"
]
  action = [
      "secretsmanager:CreateSecret",
      "secretsmanager:DeleteSecret",
      "secretsmanager:PutSecretValue",
      "secretsmanager:ListSecrets",
      "secretsmanager:GetResourcePolicy",
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret",
      "secretsmanager:ListSecretVersionIds",
      "ssm:GetParameters",
      "ssm:GetParameter"
    ]
  secret_policy_name            = "SecretsManagerAccess"
  s3_policy_name                = "AtlantisS3Access"
  assume_policy_name            = "AllowAssumeStageProd"
  s3_actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:ListBucket"
    ]
  assume_role_resources = [
      "arn:aws:iam::<ACCOUNT-ID>:role/terraform-managed-atlantis-role-production",
      "arn:aws:iam::<ACCOUNT-ID>:role/terraform-managed-atlantis-role-stage"
    ]
  repo_config_file              = "modules/ecs/server-atlantis.yaml"

  environment_variables = [
    {
      name  = "ATLANTIS_PORT"
      value = "4141"
    },
    {
      name  = "ATLANTIS_REPO_ALLOWLIST"
      value = "github.com/RameezAhmedZaka/*"
    },
    {
      name  = "ATLANTIS_ENABLE_DIFF_MARKDOWN_FORMAT"
      value = "true"
    },
    {
      name  = "ATLANTIS_ALLOW_COMMANDS"
      value = "version,plan,apply,unlock,approve_policies"
    },
    {
      name  = "ATLANTIS_HOSTNAME"
      value = "atlantis.danialdevops.com"
    },
    {
      name  = "ATLANTIS_PROTOCOL"
      value = "https"
    },
    {
      name  = "ATLANTIS_HIDE_UNCHANGED_PLAN_COMMENTS"
      value = "true"
    },
    {
      name  = "ATLANTIS_MAX_COMMENTS_PER_COMMAND"
      value = "0"
    },
    {
      name  = "ATLANTIS_FAIL_ON_PRE_WORKFLOW_HOOK_ERROR"
      value = "true"
    },
    {
      name  = "ATLANTIS_DISABLE_AUTOPLAN"
      value = "true"
    },
    {
      name  = "ATLANTIS_URL"
      value = "https://atlantis.danialdevops.com"
    },
    {
      name = "ATLANTIS_ATLANTIS_URL"
      value = "https://atlantis.danialdevops.com"
    },
    {
      name  = "ATLANTIS_AUTOPLAN_ENABLED"
      value = "false"
    }
  ]
}


github_repositories_webhook = {
  github_owner               = "RameezAhmedZaka" #organization name or user name
  create                     = false             #remains false as we dont need wehbook manually to create
  repositories               = ["ECS-Atlantis"]  # repositories to add webhook to
  insecure_ssl               = false
  content_type               = "application/json"
  events                     = ["issue_comment", "pull_request", "pull_request_review", "pull_request_review_comment"]
  github_app_id              = ""  #enter the app_id
  github_app_installation_id = "" #enter the installation_id
  atlantis_secret            = "/github/app/atlantis"
}




lb = {
  lb_name             = "atlantis-alb"
  internal            = true
  load_balancer_type  = "application"
  target_group_name   = "atlantis-tg"
  port                = 4141
  protocol            = "HTTP"
  target_type         = "ip"
  listener_port       = 80
  listener_protocol   = "HTTP"
  lb_sg_name          = "atlantis-alb-sg"
  sg_protocol         = "tcp"
  from_port           = 80
  to_port             = 80
  path                = "/"
  matcher             = "200"
  interval            = 30
  timeout             = 5
  healthy_threshold   = 2
  unhealthy_threshold = 2
  egress_protocol     = "-1"
  egress_from_port    = 0
  egress_to_port      = 0
  egress_cidr_blocks  = ["0.0.0.0/0"]
  type                = "forward"
}

atlantis_api_gateway = {
  github_ip_ranges = [
    "192.30.252.0/22",
    "185.199.108.0/22",
    "140.82.112.0/20",
    "143.55.64.0/20"
  ]
  api_name                  = "atlantis-api"
  custom_domain             = "atlantis.danialdevops.com"
  domain                    = "danialdevops.com"
  webhook_domain            = "atlantis-api.danialdevops.com"
  route_key                 = "POST /events"
  stage_name                = "prod"
  route_type                = "A"
  validation_method         = "DNS"
  authorization             = "NONE"
  requestId                 = "$context.requestId"
  lambda_action             = "lambda:InvokeFunction"
  principal                 = "apigateway.amazonaws.com"
  lambda_integration_type   = "AWS_PROXY"
  lambda_integration_method = "POST"
  lambda_path_part          = "events"
  iam_role_name             = "apigw-cloudwatch-role"
  policy_arn                = "arn:aws:iam::aws:policy/service-role/AmazonAPIGatewayPushToCloudWatchLogs"
  waf_name                  = "api-acl"
  scope                     = "REGIONAL"
  ip_address_version        = "IPV4"
  ttl                       = 60
  statement_id              = "AllowExecutionFromAPIGateway"
  region                    = "us-east-1"
  role_version              = "2012-10-17"
  effect                    = "Allow"
  service                   = "apigateway.amazonaws.com"
  action                    = "sts:AssumeRole"
}

lambda_authorizer = {
  lambda_name           = "atlantis-lambda"
  runtime               = "python3.10"
  timeout               = 10
  handler               = "webhook.lambda_handler"
  sg_name               = "lambda-sg"
  egress_protocol       = "-1"
  egress_from_port      = 0
  egress_to_port        = 0
  egress_cidr_blocks    = ["0.0.0.0/0"]
  policy_arn            = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  vpc_policy_arn        = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
  role_version          = "2012-10-17"
  action                = "sts:AssumeRole"
  effect                = "Allow"
}