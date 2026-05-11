variable "lambda_name" {
  type = string
}

variable "runtime" {
  type = string
}

variable "handler" {
  type = string
}

variable "github_webhook_secret" {
  type      = string
  sensitive = true
}

variable "lb_name" {
  type = string
}
variable "private_subnets" {
  type = list(string)
}
variable "vpc_id" {
  type = string
}
variable "timeout" {
  type = number
}
variable "sg_name" {
  type = string
}
variable "egress_protocol" {
  type = string
}
variable "egress_from_port" {
  type = number
}
variable "egress_to_port" {
  type = number
}
variable "egress_cidr_blocks" {
  type = list(string)
}
variable "policy_arn" {
  type = string
}
variable "vpc_policy_arn" {
  type = string
}
variable "role_version" {
  type = string
}
variable "action" {
  type = string
}
variable "effect" {
  type = string
}