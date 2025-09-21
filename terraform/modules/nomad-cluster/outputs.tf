output "nomad_lb_sg_id" {
  description = "The ID of the security group for the Nomad Load Balancer."
  value       = aws_security_group.nomad_lb_sg.id
}

output "nomad_server_instance_ids" {
  description = "The IDs of the Nomad server instances."
  value       = aws_instance.nomad_server[*].id
}

output "nomad_client_instance_ids" {
  description = "The IDs of the Nomad client instances."
  value       = aws_instance.nomad_client[*].id
}