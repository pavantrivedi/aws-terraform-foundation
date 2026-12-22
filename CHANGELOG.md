# Changelog

All notable changes to this project are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- Optional HTTPS on the ALB: set `certificate_arn` and the ALB serves HTTPS on 443 with a TLS 1.3/1.2 policy (`ssl_policy`), and port 80 redirects to 443. With `certificate_arn = null` (the default) nothing changes.
- CPU target-tracking scaling policy on the Auto Scaling group (`cpu_target_percent`, default 60), with `instance_warmup_seconds` and a `cpu_scaling_policy_arn` output. Terraform no longer resets `desired_capacity` on apply.
- VPC flow logs (all traffic) to CloudWatch Logs, kept `flow_logs_retention_days` (default 365).
- The VPC's default security group is managed and has no rules.
- Header image and Dependabot.

### Changed

- Checkov now fails the build on any finding (`soft_fail: false`). The remaining exceptions are inline `checkov:skip` comments with reasons.
- The README says plainly that state is local in the example and shows the S3 backend with `use_lockfile` locking; "Known trade-offs" is now "Honest limits".
- GitHub Actions are pinned to full commit SHAs with the version in a comment; `setup-tflint` is v6.3.2 with TFLint pinned to v0.66.0.
- Upgraded to the AWS provider 6 (`~> 6.75`) in the root module and both modules.
- CI workflow renamed to `ci`, consistent with the other repositories.

### Removed

- The contributing guide, security policy, code of conduct, issue and pull request templates and CODEOWNERS added after 1.0.0. This is a single-maintainer project.

## [1.0.0] - 2026-12-16

First tagged release. See the [release notes](https://github.com/pavantrivedi/aws-terraform-foundation/releases/tag/v1.0.0).

[Unreleased]: https://github.com/pavantrivedi/aws-terraform-foundation/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/pavantrivedi/aws-terraform-foundation/releases/tag/v1.0.0
