# Security Auditor - Recurring Patterns

## Terraform State Security
- **Risk**: Commented-out or missing remote backend means state is stored locally.
- Local state has no encryption, no locking, and can contain sensitive resource data.
- **Fix**: Always enable S3 backend with `encrypt = true` and DynamoDB locking.
- Watch for: entire `terraform { backend "s3" {} }` block being commented out.

## S3 Bucket: force_destroy in Production
- **Risk**: `force_destroy = true` allows `terraform destroy` to delete all bucket contents non-interactively.
- For production buckets, this is a data-loss risk if destroy is run accidentally.
- **Fix**: Set `force_destroy = false` for production; use lifecycle policies instead.

## S3 Encryption at Rest
- AWS enables SSE-S3 by default since Jan 2023, but Terraform best practice is to be explicit.
- Without `aws_s3_bucket_server_side_encryption_configuration`, the intent is unclear and audits will flag it.
- **Fix**: Add explicit SSE block. Prefer `aws:kms` with a CMK for sensitive buckets.

## CloudFront: Default Certificate & TLS Version
- `cloudfront_default_certificate = true` locks you to `TLSv1` minimum (CloudFront default).
- No `minimum_protocol_version` can be set when using the default cert.
- **Fix**: Use ACM cert (`acm_certificate_arn`) with `minimum_protocol_version = "TLSv1.2_2021"` and `ssl_support_method = "sni-only"`.

## CloudFront: No Access Logging
- Without `logging_config`, there is no record of who accessed content.
- Required for incident response and compliance (PCI-DSS, SOC2, etc.).
- **Fix**: Add `logging_config { bucket = ... include_cookies = false prefix = "cf-logs/" }`.

## S3: No Server Access Logging
- Without `aws_s3_bucket_logging`, no record of direct S3 API calls.
- **Fix**: Add `aws_s3_bucket_logging` pointing to a separate log bucket.

## CSP: unsafe-inline in style-src
- `style-src 'self' 'unsafe-inline'` allows inline styles, which widens XSS attack surface.
- **Fix**: Use nonces or hashes instead of `'unsafe-inline'`, or use an external stylesheet only.

## No WAF on CloudFront
- Without `web_acl_id`, CloudFront has no layer-7 protection against SQLi, XSS, bots, rate limiting.
- **Fix**: Create `aws_wafv2_web_acl` (CLOUDFRONT scope, must be in us-east-1) and attach via `web_acl_id`.

## OIDC Trust Policy Scoping
- OIDC sub conditions should be scoped to specific repo AND branch (not repo wildcard).
- Pattern: `token.actions.githubusercontent.com:sub` should match `repo:org/repo:ref:refs/heads/main` not `repo:org/repo:*`.

## IAM Least Privilege
- Avoid `*` in Action or Resource in IAM policies.
- S3 deploy roles should be scoped to specific bucket ARN, not `arn:aws:s3:::*`.
- CloudFront invalidation should be scoped to specific distribution ARN.

## Provider: No Default Tags
- Without `default_tags` in the AWS provider block, tags must be manually set on every resource.
- Missing tags cause compliance and cost-attribution failures.
- **Fix**: Add `default_tags { tags = { Project = var.project_name, Environment = var.environment } }` to provider.
