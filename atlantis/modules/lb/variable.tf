variable "lb_name" {
  type = string
}
variable "internal" {
  type = bool
}
variable "load_balancer_type" {
  type = string
}
variable "target_group_name" {
  type = string
}
variable "port" {
  type = number
}
variable "protocol" {
  type = string
}
variable "target_type" {
  type = string
}
variable "listener_port" {
  type = number
}
variable "listener_protocol" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "lb_sg_name" {
  type = string
}
variable "allowed_sg_id" {
  type = string
}
variable "from_port" {
  type = number
}
variable "to_port" {
  type = number
}
variable "sg_protocol" {
  type = string
}
variable "private_subnets" {
  type = list(string)
}
variable "path" {
  type = string
}
variable "matcher" {
  type = string
}
variable "timeout" {
  type = number
}
variable "healthy_threshold" {
  type = number
}
variable "unhealthy_threshold" {
  type = number
}
variable "interval" {
  type = number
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
variable "type" {
  type = string
}