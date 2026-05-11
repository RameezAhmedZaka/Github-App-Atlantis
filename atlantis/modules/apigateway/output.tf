output "atlantis_url_gui" {
  value = "https://${aws_api_gateway_rest_api.atlantis.id}.execute-api.${var.region}.amazonaws.com/${var.stage_name}"
}

output "atlantis_url_webhook" {
  value = "https://${aws_api_gateway_rest_api.atlantis.id}.execute-api.${var.region}.amazonaws.com/${var.stage_name}/events"
}


