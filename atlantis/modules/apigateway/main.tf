############################################
# LOCALS
############################################
locals {
  lambda_webhook_arn = var.lambda_webhook_arn
  allowed_ips        = var.github_ip_ranges
}

############################################
# FETCH EXISTING WAF
############################################
data "aws_wafv2_web_acl" "existing" {
  name  = var.waf_name
  scope = var.scope
}

############################################
# ROUTE53 ZONE
############################################
data "aws_route53_zone" "this" {
  name         = var.domain
  private_zone = false
}

############################################
# ACM CERT (MULTI DOMAIN)
############################################
resource "aws_acm_certificate" "atlantis" {
  domain_name = var.domain
  subject_alternative_names = compact([
    var.custom_domain,
    var.webhook_domain
  ])
  validation_method = var.validation_method
}

resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.atlantis.domain_validation_options :
    dvo.domain_name => dvo
  }

  name    = each.value.resource_record_name
  type    = each.value.resource_record_type
  zone_id = data.aws_route53_zone.this.zone_id
  records = [each.value.resource_record_value]
  ttl     = var.ttl
}

resource "aws_acm_certificate_validation" "atlantis" {
  certificate_arn         = aws_acm_certificate.atlantis.arn
  validation_record_fqdns = [for r in aws_route53_record.cert_validation : r.fqdn]
}

############################################
# API GATEWAY IAM ROLE
############################################
resource "aws_iam_role" "api_gw_cloudwatch" {
  name = "terraform-managed-${var.iam_role_name}"

  assume_role_policy = jsonencode({
    Version = var.role_version,
    Statement = [{
      Effect = var.effect,
      Principal = {
        Service = var.service
      },
      Action = var.action
    }]
  })
}

resource "aws_iam_role_policy_attachment" "api_gw_cloudwatch" {
  role       = aws_iam_role.api_gw_cloudwatch.name
  policy_arn = var.policy_arn
}

resource "aws_api_gateway_account" "this" {
  cloudwatch_role_arn = aws_iam_role.api_gw_cloudwatch.arn
}

############################################
# API GATEWAY
############################################
resource "aws_api_gateway_rest_api" "atlantis" {
  name = var.api_name
}

resource "aws_api_gateway_resource" "events" {
  rest_api_id = aws_api_gateway_rest_api.atlantis.id
  parent_id   = aws_api_gateway_rest_api.atlantis.root_resource_id
  path_part   = var.lambda_path_part
}

resource "aws_api_gateway_method" "events_post" {
  rest_api_id   = aws_api_gateway_rest_api.atlantis.id
  resource_id   = aws_api_gateway_resource.events.id
  http_method   = var.lambda_integration_method
  authorization = var.authorization
}

resource "aws_api_gateway_integration" "webhook" {
  rest_api_id             = aws_api_gateway_rest_api.atlantis.id
  resource_id             = aws_api_gateway_resource.events.id
  http_method             = aws_api_gateway_method.events_post.http_method
  integration_http_method = var.lambda_integration_method
  type                    = var.lambda_integration_type
  uri                     = "arn:aws:apigateway:${var.region}:lambda:path/2015-03-31/functions/${local.lambda_webhook_arn}/invocations"
}

############################################
# DEPLOYMENT + STAGE
############################################
resource "aws_api_gateway_deployment" "atlantis" {
  rest_api_id = aws_api_gateway_rest_api.atlantis.id

  depends_on = [
    aws_api_gateway_integration.webhook
  ]
}

resource "aws_cloudwatch_log_group" "api_gw" {
  name              = "/aws/apigateway/${var.api_name}"
  retention_in_days = var.days
}

resource "aws_api_gateway_stage" "default" {
  rest_api_id   = aws_api_gateway_rest_api.atlantis.id
  deployment_id = aws_api_gateway_deployment.atlantis.id
  stage_name    = var.stage_name

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gw.arn
    format          = jsonencode({ requestId = var.requestId })
  }

  depends_on = [aws_api_gateway_account.this]
}

############################################
# WAF ASSOCIATION
############################################
resource "aws_wafv2_web_acl_association" "api" {
  resource_arn = aws_api_gateway_stage.default.arn
  web_acl_arn  = data.aws_wafv2_web_acl.existing.arn
}

############################################
# LAMBDA PERMISSION
############################################
resource "aws_lambda_permission" "api_gw_webhook" {
  statement_id  = var.statement_id
  action        = var.lambda_action
  function_name = var.webhook_lambda_name
  principal     = var.principal
  source_arn    = "${aws_api_gateway_rest_api.atlantis.execution_arn}/*/POST/events"
}

############################################
# API GATEWAY DOMAIN
############################################
resource "aws_api_gateway_domain_name" "atlantis" {
  domain_name              = var.webhook_domain
  regional_certificate_arn = aws_acm_certificate_validation.atlantis.certificate_arn

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

resource "aws_api_gateway_base_path_mapping" "atlantis" {
  api_id      = aws_api_gateway_rest_api.atlantis.id
  stage_name  = aws_api_gateway_stage.default.stage_name
  domain_name = aws_api_gateway_domain_name.atlantis.domain_name
}

############################################
# ROUTE53 RECORDS
############################################
resource "aws_route53_record" "webhook" {
  zone_id = data.aws_route53_zone.this.zone_id
  name    = var.webhook_domain
  type    = var.route_type

  alias {
    name                   = aws_api_gateway_domain_name.atlantis.regional_domain_name
    zone_id                = aws_api_gateway_domain_name.atlantis.regional_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "ui" {
  zone_id = data.aws_route53_zone.this.zone_id
  name    = var.custom_domain
  type    = var.route_type

  alias {
    name                   = var.lb_name
    zone_id                = var.lb_zone_id
    evaluate_target_health = false
  }
}