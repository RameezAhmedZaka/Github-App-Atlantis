output "webhook_function_name" {
  value = aws_lambda_function.webhook.function_name
}

output "webhook_invoke_arn" {
  value = aws_lambda_function.webhook.arn
}

output "lambda_sg" {
  value = aws_security_group.lambda_sg.id
}
