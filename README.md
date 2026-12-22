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
    Internet((Internet)) -->|HTTPS 443, port 80 redirects<br/>plain HTTP 80 without a certificate| ALB

    subgraph VPC["VPC 10.20.0.0/16, flow logs to CloudWatch"]
        subgraph Public["Public subnets (2 AZs)"]
            ALB[Application Load Balancer]
            NAT[NAT gateway]
        end
        subgraph Private["Private subnets (2 AZs)"]
            ASG["Auto Scaling group<br/>EC2 instances, nginx<br/>CPU target tracking"]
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
| Least-exposed network | Instances live in private subnets and accept traffic only from the ALB security group; the VPC's default security group has no rules |
| HTTPS when you have a certificate | Set `certificate_arn`: the ALB serves HTTPS with a TLS 1.3/1.2 policy and port 80 redirects to 443 |
| Scales on load | Target-tracking policy keeps average CPU near `cpu_target_percent` (60 by default) between `min_size` and `max_size` |
| Network audit trail | VPC flow logs (accepted and rejected) to CloudWatch Logs, kept 365 days |
| No SSH keys | Access through SSM Session Manager (`AmazonSSMManagedInstanceCore`) |
| Hardened instances | IMDSv2 required, encrypted gp3 root volume, detailed monitoring |
| Safe rollouts | Rolling instance refresh with `min_healthy_percentage = 50` and `create_before_destroy` |
| Always-current AMI | Amazon Linux 2023 resolved from the public SSM parameter |
| CI on every change | `terraform fmt`, `validate`, TFLint and Checkov in GitHub Actions; any new Checkov finding fails the build |

## Layout

```
.
├── modules/
│   ├── vpc/          # VPC, subnets, IGW, NAT, route tables, flow logs, locked-down default SG
│   └── web-asg/      # ALB and listeners, target group, launch template, ASG and scaling policy, IAM, security groups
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

To serve HTTPS, pass an ACM certificate from the same region; port 80 then redirects to 443:

```bash
terraform apply -var 'certificate_arn=arn:aws:acm:ap-south-1:111122223333:certificate/<id>'
```

> **Cost note:** the NAT gateway and ALB bill by the hour. Destroy the stack when you are done.

### State

State is **local** in this example: `terraform apply` writes `terraform.tfstate` into `envs/dev`, with no
locking and no shared copy. That is fine for one person trying the stack and wrong for a team. For shared use,
switch to the S3 backend (commented out in `envs/dev/main.tf`) and run `terraform init -migrate-state`:

```hcl
terraform {
  backend "s3" {
    bucket       = "<your-state-bucket>" # versioning on, public access blocked, SSE-KMS
    key          = "aws-terraform-foundation/dev/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true # S3-native state locking, Terraform 1.10 or later; no DynamoDB table needed
  }
}
```

## Security scan

Checkov runs on every push and pull request and fails the build on any finding. Current result: 104 passed,
0 failed, 11 skipped. Each skip sits next to its resource with the reason (search for `checkov:skip`). One is
a false positive (an ALB-to-instance rule whose source is a security group, not a CIDR); the rest are the
limits below, or settings that switch on with a variable, such as HTTPS and deletion protection.

## Honest limits

These are deliberate simplifications for a demo, and the first things I would change for production:

- **Local state.** See [State](#state). Nothing here creates the state bucket.
- **HTTPS needs your certificate.** Without `certificate_arn` the ALB serves plain HTTP on port 80. With it,
  TLS ends at the ALB and the ALB talks HTTP to the instances inside the VPC.
- **No ALB access logs and no WAF.** Access logs need a log bucket with an ELB delivery policy; WAF needs an
  `aws_wafv2_web_acl`. Both are skipped in Checkov with that reason.
- **Single NAT gateway.** Cheaper, but one AZ is a failure domain. Set `single_nat_gateway = false` for one NAT per AZ.
- **Open ingress by default.** `allowed_ingress_cidrs` defaults to `0.0.0.0/0`. Restrict it or put WAF in front.
- **Deletion protection off.** `enable_deletion_protection` defaults to `false` so the demo can be destroyed.
- **Flow logs use the CloudWatch service key**, not a customer-managed KMS key.
- **CI does not plan or apply.** It has no AWS credentials; an OIDC role for `terraform plan` on pull requests is on the roadmap.

## Roadmap

- [x] HTTPS with ACM and a redirect (bring your own certificate)
- [ ] Remote state bootstrap module
- [ ] GitHub OIDC role so CI can run `terraform plan` on pull requests without long-lived keys
- [ ] EKS module and a GitOps (Argo CD) layer on top of this network

## Changelog

[CHANGELOG.md](CHANGELOG.md) records what changed in each release.

## License

MIT
