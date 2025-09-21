output "nomad_ui_url" {
  description = "The URL for the Nomad UI."
  value       = "http://${aws_lb.nomad_lb.dns_name}:4646/ui"
}

output "nomad_bootstrap_token" {
  description = "The initial Nomad management token."
  value       = "Run 'aws ssm get-parameter --name \"/nomad/${var.cluster_name}/bootstrap_token\" --with-decryption --query \"Parameter.Value\" --output text'"
  sensitive   = true
}