data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

locals {
  account_id  = data.aws_caller_identity.current.account_id
  environment = var.environment
}

# Policy 1: Core Infrastructure Services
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

# Policy 2: Data & Analytics Services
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

# Policy 3: Networking & Content Delivery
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

# Policy 4: Application Services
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

# Policy 5: Security & Monitoring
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

# Policy 6: IAM Management
resource "aws_iam_policy" "iam_management" {
  name        = "terraform-managed-atlantis-iam-${var.environment}"
  description = "IAM management permissions for Terraform"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "IamReadAccess"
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
        Sid    = "IamManageInstanceProfiles"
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
        Sid    = "IamManageRoles"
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
        Sid    = "IamManageInlineAndAttachedRolePolicies"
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
        Sid    = "IamManagePolicies"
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
        Sid    = "IamManageGroupPolicy"
        Effect = "Allow"
        Action = [
          "iam:PutGroupPolicy"
        ]
        Resource = "arn:aws:iam::${local.account_id}:group/terraform-managed-*"
      },
      {
        Sid    = "IamPassRole"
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
        Sid    = "IamCreateServiceLinkedRole"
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
        Sid    = "DenySensitiveAccountOperations"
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

locals {
  terraform_policies = {
    core       = aws_iam_policy.core_infrastructure.arn
    data       = aws_iam_policy.data_analytics.arn
    networking = aws_iam_policy.networking.arn
    app        = aws_iam_policy.application_services.arn
    security   = aws_iam_policy.security_monitoring.arn
    iam        = aws_iam_policy.iam_management.arn
  }
}

resource "aws_iam_role_policy_attachment" "policy_attach" {
  for_each = var.terraform_role_name != null ? local.terraform_policies : {}

  role       = var.terraform_role_name
  policy_arn = each.value
}