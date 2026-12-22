terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }

  # State is LOCAL in this example: terraform.tfstate is written to this
  # directory, with no locking and no shared copy. For anything shared, use the
  # S3 backend below. use_lockfile locks with an S3 conditional write (Terraform
  # 1.10 or later), so no DynamoDB table is needed. The bucket should have
  # versioning on, public access blocked, and SSE-KMS.
  #
  # backend "s3" {
  #   bucket       = "<your-state-bucket>"
  #   key          = "aws-terraform-foundation/dev/terraform.tfstate"
  #   region       = "ap-south-1"
  #   encrypt      = true
  #   use_lockfile = true
  # }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = local.tags
  }
}

data "aws_availability_zones" "available" {
  #checkov:skip=CKV_AWS_394:Only the first two zones are used (slice below, names come back sorted), so a newly added zone does not change the selection
  state = "available"
}

locals {
  name = "${var.project}-${var.environment}"
  azs  = slice(data.aws_availability_zones.available.names, 0, 2)

  tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

module "vpc" {
  source = "../../modules/vpc"

  name                 = local.name
  cidr                 = "10.20.0.0/16"
  azs                  = local.azs
  public_subnet_cidrs  = ["10.20.0.0/24", "10.20.1.0/24"]
  private_subnet_cidrs = ["10.20.10.0/24", "10.20.11.0/24"]
  single_nat_gateway   = true # one NAT keeps dev cheap; use false for prod
  tags                 = local.tags
}

module "web" {
  source = "../../modules/web-asg"

  name               = local.name
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids
  instance_type      = var.instance_type
  min_size           = 2
  max_size           = 4
  desired_capacity   = 2
  cpu_target_percent = var.cpu_target_percent
  certificate_arn    = var.certificate_arn
  tags               = local.tags
}
