# This is the root module, which uses our other modules.

# 1. Create Networking
module "network" {
  source       = "./modules/network"
  cluster_name = var.cluster_name
  aws_region   = var.aws_region
}

# 2. Create Nomad Cluster (Servers and Clients)
module "nomad_cluster" {
  source             = "./modules/nomad-cluster"
  cluster_name       = var.cluster_name
  nomad_server_count = var.nomad_server_count
  nomad_client_count = var.nomad_client_count
  private_subnets    = module.network.private_subnets
  public_subnets     = module.network.public_subnets
  vpc_id             = module.network.vpc_id
}

# 3. Create Load Balancer for Nomad UI and Applications
resource "aws_lb" "nomad_lb" {
  name               = "${var.cluster_name}-lb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [module.nomad_cluster.nomad_lb_sg_id]
  subnets            = module.network.public_subnets
}

resource "aws_lb_target_group" "nomad_tg" {
  name        = "${var.cluster_name}-tg"
  port        = 4646
  protocol    = "HTTP"
  vpc_id      = module.network.vpc_id
  target_type = "instance"
  health_check {
    path = "/v1/agent/health"
  }
}

resource "aws_lb_listener" "nomad_listener" {
  load_balancer_arn = aws_lb.nomad_lb.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.nomad_tg.arn
  }
}

# 4. Attach Nomad servers to the Load Balancer
resource "aws_lb_target_group_attachment" "nomad_server_attachment" {
  count            = var.nomad_server_count
  target_group_arn = aws_lb_target_group.nomad_tg.arn
  target_id        = module.nomad_cluster.nomad_server_instance_ids[count.index]
  port             = 4646
}

# 5. Deploy the Nomad job after the cluster is stable.
# This requires running 'terraform apply' a second time after the cluster is provisioned.
# The Nomad provider depends on a running cluster.
# A proper CI/CD pipeline would handle this in two distinct stages.
# For this one-shot script, we will provision the cluster first, then deploy the job.
# The user will need to run `terraform apply` twice.