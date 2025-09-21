# ... (create security groups, IAM roles for EC2 instances)

# Launch Template for Nomad Servers
resource "aws_launch_template" "nomad_server" {
  # ... (instance type, AMI, etc.)
  user_data = base64encode(templatefile("${path.module}/../../scripts/install-nomad.sh", {
    role         = "server"
    cluster_name = var.cluster_name
    server_count = var.nomad_server_count
    # Pass in other variables for Nomad configuration
  }))
}

# Launch Template for Nomad Clients
resource "aws_launch_template" "nomad_client" {
  # ... (instance type, AMI, etc.)
  user_data = base64encode(templatefile("${path.module}/../../scripts/install-nomad.sh", {
    role         = "client"
    cluster_name = var.cluster_name
    # Pass in other variables for Nomad configuration
  }))
}

# Auto Scaling Group for Nomad Servers
resource "aws_autoscaling_group" "nomad_servers" {
  # ... (configure ASG with launch template, private subnets)
}

# Auto Scaling Group for Nomad Clients
resource "aws_autoscaling_group" "nomad_clients" {
  # ... (configure ASG with launch template, private subnets)
}