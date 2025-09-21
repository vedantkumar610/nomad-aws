variable "aws_region" {
  description = "The AWS region to deploy the cluster in."
  type        = string
  default     = "us-east-1"
}

variable "cluster_name" {
  description = "A name for the Nomad cluster."
  type        = string
  default     = "nomad-cluster"
}

variable "nomad_server_count" {
  description = "The number of Nomad servers to deploy. Must be an odd number (1, 3, 5)."
  type        = number
  default     = 3
}

variable "nomad_client_count" {
  description = "The number of Nomad clients to deploy."
  type        = number
  default     = 2
}