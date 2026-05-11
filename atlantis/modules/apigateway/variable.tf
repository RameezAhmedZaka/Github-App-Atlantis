variable "api_name" {
  type = string
}

variable "stage_name" {
  type = string
}

variable "route_type" {
  type = string
}

variable "route_key" {
  type = string
}

variable "region" {
  type = string
}

variable "domain" {
  type = string
}

variable "custom_domain" {
  type = string
}

variable "webhook_domain" {
  type = string
}

variable "validation_method" {
  type = string
}

variable "ttl" {
  type = number
}

variable "webhook_lambda_name" {
  type = string
}

variable "lambda_webhook_arn" {
  type = string
}

variable "lambda_path_part" {
  type = string
}

variable "lambda_integration_type" {
  type = string
}

variable "lambda_integration_method" {
  type = string
}

variable "statement_id" {
  type = string
}

variable "principal" {
  type = string
}

variable "action" {
  type = string
}

variable "iam_role_name" {
  type = string
}

variable "policy_arn" {
  type = string
}

variable "days" {
  type = string
}

variable "lb_name" {
  type = string
}

variable "lb_zone_id" {
  type = string
}

variable "waf_name" {
  type = string
}

variable "scope" {
  type = string
}

variable "ip_address_version" {
  type = string
}

variable "github_ip_ranges" {
  type = list(string)
}

variable "lambda_action" {
  type = string
}

variable "requestId" {
  type = string
}

variable "authorization" {
  type = string
}

variable "role_version" {
  type = string
}

variable "effect" {
  type = string
}

variable "service" {
  type = string
}