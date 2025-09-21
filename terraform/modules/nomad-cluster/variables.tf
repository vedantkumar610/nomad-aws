variable "cluster_name" {
  description = "A name for the Nomad cluster, used for tagging resources."
  type        = string
}

variable "private_subnets" {
  description = "The private subnets to launch Nomad nodes in."
  type        = list(string)
}

variable "public_subnets" {
  description = "The public subnets for the load balancer."
  type        = list(string)
}

variable "vpc_id" {
  description = "The VPC ID to deploy the cluster into."
  type        = string
}

variable "nomad_server_count" {
  description = "The number of Nomad servers to deploy."
  type        = number
  default     = 3
}

variable "nomad_client_count" {
  description = "The number of Nomad clients to deploy."
  type        = number
  default     = 2
}