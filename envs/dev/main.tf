terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }

  # Remote state: uncomment and fill in once you have an S3 bucket with a
  # DynamoDB lock table (or use `use_lockfile = true` on recent Terraform).
  #
  # backend "s3" {
  #   bucket         = "<your-state-bucket>"
  #   key            = "aws-terraform-foundation/dev/terraform.tfstate"
  #   region         = "ap-south-1"
  #   dynamodb_table = "<your-lock-table>"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = local.tags
  }
}

data "aws_availability_zones" "available" {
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
  tags               = local.tags
}
