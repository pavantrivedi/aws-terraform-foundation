<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/header-dark.svg">
  <img src="docs/assets/header.svg" alt="aws-terraform-foundation" width="100%">
</picture>

[![terraform-ci](https://github.com/pavantrivedi/aws-terraform-foundation/actions/workflows/terraform-ci.yml/badge.svg)](https://github.com/pavantrivedi/aws-terraform-foundation/actions/workflows/terraform-ci.yml)
[![release](https://img.shields.io/github/v/release/pavantrivedi/aws-terraform-foundation)](https://github.com/pavantrivedi/aws-terraform-foundation/releases)
![license](https://img.shields.io/badge/license-MIT-blue)

A small, production-style AWS foundation in Terraform: a multi-AZ VPC and a load-balanced web tier in private subnets, built from reusable modules and checked by CI on every change.

## Architecture

```mermaid
flowchart TB
    Internet((Internet)) --> ALB

    subgraph VPC["VPC 10.20.0.0/16"]
        subgraph Public["Public subnets (2 AZs)"]
            ALB[Application Load Balancer]
            NAT[NAT gateway]
        end
        subgraph Private["Private subnets (2 AZs)"]
            ASG["Auto Scaling group<br/>EC2 instances, nginx"]
        end
    end

    ALB -->|HTTP 80, SG to SG| ASG
    ASG -->|outbound only| NAT --> Internet
    SSM[AWS Systems Manager] -.->|Session Manager, no SSH| ASG
```

## What it demonstrates

| Practice | How |
|---|---|
| Reusable modules | `modules/vpc` and `modules/web-asg`, composed in `envs/dev` |
| Least-exposed network | Instances live in private subnets and accept traffic only from the ALB security group |
| No SSH keys | Access through SSM Session Manager (`AmazonSSMManagedInstanceCore`) |
| Hardened instances | IMDSv2 required, encrypted gp3 root volume, detailed monitoring |
| Safe rollouts | Rolling instance refresh with `min_healthy_percentage = 50` and `create_before_destroy` |
| Always-current AMI | Amazon Linux 2023 resolved from the public SSM parameter |
| CI on every change | `terraform fmt`, `validate`, TFLint and a Checkov scan in GitHub Actions |

## Layout

```
.
├── modules/
│   ├── vpc/          # VPC, public/private subnets, IGW, NAT, route tables
│   └── web-asg/      # ALB, target group, launch template, ASG, IAM, security groups
├── envs/
│   └── dev/          # Root module wiring the modules together
└── .github/workflows/terraform-ci.yml
```

## Usage

Requires Terraform `>= 1.6` and AWS credentials with permission to create the resources above.

```bash
cd envs/dev
terraform init
terraform plan
terraform apply
# open the alb_dns_name output in a browser, then:
terraform destroy
```

> **Cost note:** the NAT gateway and ALB bill by the hour. Destroy the stack when you are done.

## Known trade-offs

These are deliberate simplifications for a demo, and the first things I would change for production:

- **HTTP only.** The listener is plain HTTP on port 80. Production needs an ACM certificate, an HTTPS listener and an HTTP→HTTPS redirect.
- **Single NAT gateway.** Cheaper, but one AZ is a failure domain. Set `single_nat_gateway = false` for one NAT per AZ.
- **No ALB access logs or VPC flow logs.** Both should ship to S3 or CloudWatch.
- **Open ingress by default.** `allowed_ingress_cidrs` defaults to `0.0.0.0/0`. Restrict it or put WAF in front.
- **Local state.** `envs/dev/main.tf` has a commented S3 backend block to enable remote state with locking.

The Checkov job runs in report-only mode (`soft_fail: true`) because of the items above.

## Roadmap

- [ ] HTTPS with ACM and a redirect
- [ ] Remote state bootstrap module
- [ ] GitHub OIDC role so CI can run `terraform plan` on pull requests without long-lived keys
- [ ] EKS module and a GitOps (Argo CD) layer on top of this network

## Contributing

Issues and pull requests are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) lists the checks to run
locally, [SECURITY.md](SECURITY.md) explains how to report a vulnerability privately, and
[CHANGELOG.md](CHANGELOG.md) records what changed in each release.

## License

MIT
