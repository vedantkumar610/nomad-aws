terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    nomad = {
      source = "hashicorp/nomad"
      version = "1.4.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# The Nomad provider will be configured after the cluster is up.
# We will use environment variables for this.
provider "nomad" {}