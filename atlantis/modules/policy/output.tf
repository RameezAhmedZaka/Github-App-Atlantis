output "policies" {
  value = {
    core       = aws_iam_policy.core_infrastructure
    data       = aws_iam_policy.data_analytics
    networking = aws_iam_policy.networking
    app        = aws_iam_policy.application_services
    security   = aws_iam_policy.security_monitoring
    iam        = aws_iam_policy.iam_management
  }
}