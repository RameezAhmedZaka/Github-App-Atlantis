data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

data "archive_file" "webhook_zip" {
  type        = "zip"
  source_file = "${path.module}/webhook.py"
  output_path = "${path.module}/webhook.zip"
}

resource "aws_iam_role" "lambda_exec" {
  name = "terraform-managed-${var.lambda_name}-role"

  assume_role_policy = jsonencode({
    Version = var.role_version
    Statement = [{
      Action    = var.action
      Effect    = var.effect
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = var.policy_arn
}

resource "aws_iam_role_policy_attachment" "lambda_vpc_access" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = var.vpc_policy_arn
}

resource "aws_security_group" "lambda_sg" {
  name   = var.sg_name
  vpc_id = var.vpc_id

  egress {
    protocol    = var.egress_protocol
    from_port   = var.egress_from_port
    to_port     = var.egress_to_port
    cidr_blocks = var.egress_cidr_blocks
  }
}

resource "aws_lambda_function" "webhook" {
  function_name = var.lambda_name
  role          = aws_iam_role.lambda_exec.arn
  handler       = var.handler
  runtime       = var.runtime
  timeout       = var.timeout

  filename         = data.archive_file.webhook_zip.output_path
  source_code_hash = data.archive_file.webhook_zip.output_base64sha256

  vpc_config {
    subnet_ids         = var.private_subnets
    security_group_ids = [aws_security_group.lambda_sg.id]
  }

  environment {
    variables = {
      GITHUB_SECRET = var.github_webhook_secret
      LB_URL        = "http://${var.lb_name}"
    }
  }
}