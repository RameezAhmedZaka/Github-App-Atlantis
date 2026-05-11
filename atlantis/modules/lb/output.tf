output "lb_listener_arn" {
  value = aws_lb_listener.atlantis_listener.arn
}
output "target_group_arn" {
  value = aws_lb_target_group.atlantis_tg.arn
}
output "lb_name" {
  value = aws_lb.atlantis_alb.dns_name
}
output "lb_arn" {
  value = aws_lb.atlantis_alb.arn
}
output "lb_zone_id" {
  value = aws_lb.atlantis_alb.zone_id
}
output "lb_sg" {
  value = aws_security_group.lb.id
}