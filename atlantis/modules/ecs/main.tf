data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

locals {
  account_id  = data.aws_caller_identity.current.account_id
  environment = var.environment

  terraform_policies = {
    core       = aws_iam_policy.core_infrastructure.arn
    data       = aws_iam_policy.data_analytics.arn
    networking = aws_iam_policy.networking.arn
    app        = aws_iam_policy.application_services.arn
    security   = aws_iam_policy.security_monitoring.arn
    iam        = aws_iam_policy.iam_management.arn
  }
}


resource "aws_ecs_cluster" "cluster" {
  name = var.cluster_name
}

resource "aws_ecs_cluster_capacity_providers" "fargate" {
  cluster_name = aws_ecs_cluster.cluster.name

  capacity_providers = var.capacity_providers

  default_capacity_provider_strategy {
    base              = var.base
    weight            = var.weight
    capacity_provider = var.capacity_provider
  }
}

resource "aws_ecs_service" "atlantis_service" {
  name            = var.ecs_service_name
  cluster         = aws_ecs_cluster.cluster.id
  task_definition = aws_ecs_task_definition.backend_task.arn
  desired_count   = var.desired_count_service
  launch_type     = var.launch_type

  network_configuration {
    subnets          = var.private_subnets
    security_groups  = [aws_security_group.backend_service.id]
    assign_public_ip = var.assign_public_ip
  }

  load_balancer {
    container_name   = var.container_name
    container_port   = var.container_port
    target_group_arn = var.backend_target_group_arn
  }
}

resource "aws_ecs_task_definition" "backend_task" {
  family = var.backend_task_family

  network_mode             = var.network_mode
  requires_compatibilities = var.requires_compatibilities

  cpu    = var.cpu
  memory = var.memory

  runtime_platform {
    operating_system_family = var.operating_system_family
    cpu_architecture        = var.cpu_architecture
  }

  execution_role_arn = aws_iam_role.backend_execution_role.arn
  task_role_arn      = aws_iam_role.backend_task_role.arn

  container_definitions = jsonencode([
    {
      name      = var.container_name
      image     = var.image
      cpu       = var.container_cpu
      memory    = var.container_memory
      essential = var.container_essential
      command   = var.command

      portMappings = [
        {
          name          = var.container_name
          containerPort = var.containerPort
          hostPort      = var.hostPort
        }
      ]

      environment = concat(
        var.environment_variables,
        [
          {
            name  = "ATLANTIS_REPO_CONFIG_JSON"
            value = var.repo_config_json
          },
          {
            name  = "ATLANTIS_GH_APP_ID"
            value = var.gh_app_id
          },
          {
            name  = "ATLANTIS_GH_WEBHOOK_SECRET"
            value = var.github_webhook_secret
          }
        ]
      )

      secrets = [
        {
          name      = "ATLANTIS_GH_APP_KEY"
          valueFrom = "${var.atlantis_secret}:private_key::"
        }
      ]

      logConfiguration = {
        logDriver = var.log_driver
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.backend.name
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = var.log_stream_prefix
        }
      }
    }
  ])

  tags = {}
}

resource "aws_cloudwatch_log_group" "backend" {
  name              = var.backend_cloudwatch_group_name
  retention_in_days = var.log_retention
}

resource "aws_security_group" "backend_service" {
  name        = var.backend_service_sg
  description = var.backend_sg_description
  vpc_id      = var.vpc_id

  ingress {
    protocol    = var.protocol
    from_port   = var.from_port
    to_port     = var.to_port
    cidr_blocks = var.cidr_blocks
  }

  ingress {
    protocol    = var.protocol
    from_port   = var.from_port
    to_port     = var.to_port
    security_groups = [var.lb_sg]
  }

  egress {
    protocol    = var.egress_protocol
    from_port   = var.egress_from_port
    to_port     = var.egress_to_port
    cidr_blocks = var.egress_cidr_blocks
  }
}

data "aws_iam_policy_document" "ecs_assume_role_policy_doc" {
  version = var.role_version

  statement {
    actions = [
      "sts:AssumeRole"
    ]
    effect = "Allow"
    principals {
      type = "Service"
      identifiers = [
        "ecs-tasks.amazonaws.com"
      ]
    }
    sid = ""
  }
}

resource "aws_iam_role" "backend_task_role" {
  name               = var.backend_task_role_name
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role_policy_doc.json
}

data "aws_iam_policy_document" "allow_all_secrets_manager_doc" {
  version = var.role_version

  statement {
    actions = var.action
    effect    = "Allow"
    resources = ["*"]
    sid       = ""
  }
}

resource "aws_iam_policy" "secrets_manager_access" {
  name   = var.secret_policy_name
  policy = data.aws_iam_policy_document.allow_all_secrets_manager_doc.json
}

resource "aws_iam_policy" "core_infrastructure" {
  name        = "terraform-managed-atlantis-core-${var.environment}"
  description = "Core infrastructure permissions for Terraform"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CoreManageEC2ECRSSMAutoscaling"
        Effect = "Allow"
        Action = [
          "ec2:*",
          "ecr:*",
          "ssm:*",
          "autoscaling:*",
          "application-autoscaling:*"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:ResourceAccount" = local.account_id
          }
        }
      },
      {
        Sid    = "CoreReadOnlyEKS"
        Effect = "Allow"
        Action = [
          "eks:Describe*",
          "eks:List*"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:ResourceAccount" = local.account_id
          }
        }
      },
      {
        Sid    = "CoreReadOnlyKafka"
        Effect = "Allow"
        Action = [
          "kafka:Describe*",
          "kafka:Get*",
          "kafka:List*"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:ResourceAccount" = local.account_id
          }
        }
      }
    ]
  })
}

resource "aws_iam_policy" "data_analytics" {
  name        = "terraform-managed-atlantis-data-${var.environment}"
  description = "Data and analytics permissions for Terraform"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DataReadOnlyGlueAthenaRDS"
        Effect = "Allow"
        Action = [
          "glue:Get*",
          "glue:List*",
          "athena:Get*",
          "athena:List*",
          "rds:Describe*",
          "rds:List*"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:ResourceAccount" = local.account_id
          }
        }
      },
      {
        Sid    = "DataBucketConfigOnly"
        Effect = "Allow"
        Action = [
          "s3:ListAllMyBuckets",
          "s3:GetBucketLocation",
          "s3:GetBucketVersioning",
          "s3:GetBucketPolicy",
          "s3:GetBucketAcl",
          "s3:GetBucketCORS",
          "s3:GetBucketLogging",
          "s3:GetBucketNotification",
          "s3:GetBucketPublicAccessBlock",
          "s3:GetBucketTagging",
          "s3:GetBucketWebsite",
          "s3:GetBucketRequestPayment",
          "s3:GetEncryptionConfiguration",
          "s3:GetLifecycleConfiguration",
          "s3:GetReplicationConfiguration",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::*"
        ]
      },
      {
        Sid    = "DataManageDynamoDB"
        Effect = "Allow"
        Action = [
          "dynamodb:*"
        ]
        Resource = [
          "arn:aws:dynamodb:${data.aws_region.current.name}:${local.account_id}:table/*",
          "arn:aws:dynamodb:${data.aws_region.current.name}:${local.account_id}:table/*/index/*"
        ]
      }
    ]
  })
}

resource "aws_iam_policy" "networking" {
  name        = "terraform-managed-atlantis-networking-${var.environment}"
  description = "Networking permissions for Terraform"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "NetworkingManageELB"
        Effect = "Allow"
        Action = [
          "elasticloadbalancing:*"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:ResourceAccount" = local.account_id
          }
        }
      },
      {
        Sid    = "NetworkingManageRoute53"
        Effect = "Allow"
        Action = [
          "route53:*"
        ]
        Resource = "*"
      },
      {
        Sid    = "NetworkingManageCloudFront"
        Effect = "Allow"
        Action = [
          "cloudfront:*"
        ]
        Resource = "*"
      },
      {
        Sid    = "NetworkingManageACM"
        Effect = "Allow"
        Action = [
          "acm:*"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:ResourceAccount" = local.account_id
          }
        }
      }
    ]
  })
}

resource "aws_iam_policy" "application_services" {
  name        = "terraform-managed-atlantis-app-${var.environment}"
  description = "Application service permissions for Terraform"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AppManageLambda"
        Effect = "Allow"
        Action = [
          "lambda:*"
        ]
        Resource = [
          "arn:aws:lambda:${data.aws_region.current.name}:${local.account_id}:function:*",
          "arn:aws:lambda:${data.aws_region.current.name}:${local.account_id}:layer:*:*"
        ]
      },
      {
        Sid    = "AppManageApiGateway"
        Effect = "Allow"
        Action = [
          "apigateway:*"
        ]
        Resource = "*"
      },
      {
        Sid    = "AppManageSNS"
        Effect = "Allow"
        Action = [
          "sns:*"
        ]
        Resource = [
          "arn:aws:sns:${data.aws_region.current.name}:${local.account_id}:*"
        ]
      },
      {
        Sid    = "AppManageSQS"
        Effect = "Allow"
        Action = [
          "sqs:*"
        ]
        Resource = [
          "arn:aws:sqs:${data.aws_region.current.name}:${local.account_id}:*"
        ]
      },
      {
        Sid    = "AppManageEvents"
        Effect = "Allow"
        Action = [
          "events:*"
        ]
        Resource = [
          "arn:aws:events:${data.aws_region.current.name}:${local.account_id}:rule/*",
          "arn:aws:events:${data.aws_region.current.name}:${local.account_id}:event-bus/*",
          "arn:aws:events:${data.aws_region.current.name}:${local.account_id}:archive/*",
          "arn:aws:events:${data.aws_region.current.name}:${local.account_id}:replay/*",
          "arn:aws:events:${data.aws_region.current.name}:${local.account_id}:connection/*",
          "arn:aws:events:${data.aws_region.current.name}:${local.account_id}:api-destination/*"
        ]
      },
      {
        Sid    = "AppManageScheduler"
        Effect = "Allow"
        Action = [
          "scheduler:*"
        ]
        Resource = [
          "arn:aws:scheduler:${data.aws_region.current.name}:${local.account_id}:schedule/*/*",
          "arn:aws:scheduler:${data.aws_region.current.name}:${local.account_id}:schedule-group/*"
        ]
      }
    ]
  })
}

resource "aws_iam_policy" "security_monitoring" {
  name        = "terraform-managed-atlantis-security-${var.environment}"
  description = "Security and monitoring permissions for Terraform"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "SecurityManageCloudWatch"
        Effect = "Allow"
        Action = [
          "cloudwatch:*"
        ]
        Resource = "*"
      },
      {
        Sid    = "SecurityManageLogs"
        Effect = "Allow"
        Action = [
          "logs:*"
        ]
        Resource = [
          "arn:aws:logs:${data.aws_region.current.name}:${local.account_id}:log-group:*",
          "arn:aws:logs:${data.aws_region.current.name}:${local.account_id}:log-group:*:log-stream:*"
        ]
      },
      {
        Sid    = "SecurityManageKMS"
        Effect = "Allow"
        Action = [
          "kms:*"
        ]
        Resource = [
          "arn:aws:kms:${data.aws_region.current.name}:${local.account_id}:key/*",
          "arn:aws:kms:${data.aws_region.current.name}:${local.account_id}:alias/*"
        ]
      },
      {
        Sid    = "SecurityManageSecretsManager"
        Effect = "Allow"
        Action = [
          "secretsmanager:*"
        ]
        Resource = [
          "arn:aws:secretsmanager:${data.aws_region.current.name}:${local.account_id}:secret:*"
        ]
      },
      {
        Sid    = "SecurityReadOnlyWAF"
        Effect = "Allow"
        Action = [
          "waf:Get*",
          "waf:List*",
          "wafv2:Get*",
          "wafv2:List*"
        ]
        Resource = "*"
      },
      {
        Sid    = "SecurityManageGrafana"
        Effect = "Allow"
        Action = [
          "grafana:*"
        ]
        Resource = [
          "arn:aws:grafana:${data.aws_region.current.name}:${local.account_id}:/workspaces/*"
        ]
      },
      {
        Sid    = "SecurityReadOnlyAPS"
        Effect = "Allow"
        Action = [
          "aps:Get*",
          "aps:List*"
        ]
        Resource = [
          "arn:aws:aps:${data.aws_region.current.name}:${local.account_id}:workspace/*"
        ]
      }
    ]
  })
}

resource "aws_iam_policy" "iam_management" {
  name        = "terraform-managed-atlantis-iam-${var.environment}"
  description = "IAM management permissions for Terraform"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "iam:GetPolicyVersion",
          "iam:GetInstanceProfile",
          "iam:GetPolicy",
          "iam:GetRole",
          "iam:GetRolePolicy",
          "iam:ListRoles",
          "iam:ListInstanceProfilesForRole",
          "iam:ListRolePolicies",
          "iam:ListAttachedRolePolicies",
          "iam:ListPolicies",
          "iam:ListPolicyVersions"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "iam:CreateInstanceProfile",
          "iam:AddRoleToInstanceProfile",
          "iam:RemoveRoleFromInstanceProfile",
          "iam:DeleteInstanceProfile"
        ]
        Resource = "arn:aws:iam::${local.account_id}:instance-profile/terraform-managed-*"
      },
      {
        Effect = "Allow"
        Action = [
          "iam:CreateRole",
          "iam:DeleteRole",
          "iam:UpdateRole",
          "iam:UpdateAssumeRolePolicy"
        ]
        Resource = "arn:aws:iam::${local.account_id}:role/terraform-managed-*"
      },
      {
        Effect = "Allow"
        Action = [
          "iam:AttachRolePolicy",
          "iam:DetachRolePolicy",
          "iam:PutRolePolicy",
          "iam:DeleteRolePolicy"
        ]
        Resource = "arn:aws:iam::${local.account_id}:role/terraform-managed-*"
      },
      {
        Effect = "Allow"
        Action = [
          "iam:CreatePolicy",
          "iam:CreatePolicyVersion",
          "iam:DeletePolicy",
          "iam:DeletePolicyVersion",
          "iam:SetDefaultPolicyVersion"
        ]
        Resource = "arn:aws:iam::${local.account_id}:policy/terraform-managed-*"
      },
      {
        Effect = "Allow"
        Action = [
          "iam:PutGroupPolicy"
        ]
        Resource = "arn:aws:iam::${local.account_id}:group/terraform-managed-*"
      },
      {
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = [
          "arn:aws:iam::${local.account_id}:role/terraform-managed-*"
        ]
        Condition = {
          StringEquals = {
            "iam:PassedToService" = [
              "ec2.amazonaws.com",
              "lambda.amazonaws.com",
              "eks.amazonaws.com",
              "ecs-tasks.amazonaws.com",
              "ssm.amazonaws.com"
            ]
          }
        }
      },
      {
        Effect = "Allow"
        Action = [
          "iam:CreateServiceLinkedRole"
        ]
        Resource = "arn:aws:iam::${local.account_id}:role/aws-service-role/*"
        Condition = {
          StringEquals = {
            "iam:AWSServiceName" = [
              "autoscaling.amazonaws.com",
              "ec2scheduled.amazonaws.com",
              "elasticloadbalancing.amazonaws.com",
              "spot.amazonaws.com",
              "spotfleet.amazonaws.com",
              "transitgateway.amazonaws.com",
              "redshift.amazonaws.com"
            ]
          }
        }
      },
      {
        Effect = "Deny"
        Action = [
          "iam:*User*",
          "iam:*Login*",
          "iam:*Group*",
          "aws-portal:*",
          "budgets:*",
          "config:*",
          "directconnect:*",
          "aws-marketplace:*",
          "aws-marketplace-management:*",
          "ec2:*ReservedInstances*"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "admin_access" {
  for_each = local.terraform_policies

  role       = aws_iam_role.backend_task_role.name
  policy_arn = each.value
}

resource "aws_iam_role" "backend_execution_role" {
  name               = var.backend_execution_role_name
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role_policy_doc.json
}

resource "aws_iam_role_policy_attachment" "execution_role_attachment" {
  for_each = toset(var.execution_role_policies)

  role       = aws_iam_role.backend_execution_role.name
  policy_arn = each.value
}

resource "aws_iam_role_policy_attachment" "attach_secrets_to_execution_role" {
  role       = aws_iam_role.backend_execution_role.name
  policy_arn = aws_iam_policy.secrets_manager_access.arn
}

data "aws_iam_policy_document" "assume_stage_prod_roles" {
  statement {
    effect = "Allow"
    actions = [
      "sts:AssumeRole"
    ]

    resources = var.assume_role_resources
  }
}

resource "aws_iam_policy" "assume_stage_prod_policy" {
  name   = var.assume_policy_name
  policy = data.aws_iam_policy_document.assume_stage_prod_roles.json
}

resource "aws_iam_role_policy_attachment" "attach_assume_policy" {
  role       = aws_iam_role.backend_task_role.name
  policy_arn = aws_iam_policy.assume_stage_prod_policy.arn
}

# IAM policy for S3 access (only your TF state bucket)
data "aws_iam_policy_document" "s3_access_doc" {
  statement {
    actions = var.s3_actions
    resources = ["*"]
  }
}

resource "aws_iam_policy" "s3_access_policy" {
  name   = var.s3_policy_name
  policy = data.aws_iam_policy_document.s3_access_doc.json
}

# Attach S3 policy to backend_task_role
resource "aws_iam_role_policy_attachment" "attach_s3_to_task_role" {
  role       = aws_iam_role.backend_task_role.name
  policy_arn = aws_iam_policy.s3_access_policy.arn
}