# Security Auditor - Persistent Memory

## Project Context
- Project: praveen-frontend (Static HTML/CSS portfolio on S3 + CloudFront)
- Terraform files: main.tf, variables.tf, outputs.tf, providers.tf, backend.tf
- See patterns.md for detailed recurring issue patterns.

## Key Findings Patterns (this project)
- Backend is commented out → local state risk (HIGH) — see patterns.md
- force_destroy=true on production S3 bucket (HIGH)
- No explicit S3 server-side encryption resource (MEDIUM)
- cloudfront_default_certificate with no minimum TLS version pinned (MEDIUM)
- No CloudFront access logging (MEDIUM)
- No S3 server access logging (MEDIUM)
- CSP uses unsafe-inline for style-src (LOW)
- No WAF on CloudFront (LOW)
- No geo_restriction (LOW)
- No provider default_tags (LOW)

## Confirmed Secure Patterns (this project)
- S3 public access block: all 4 flags = true
- OAC used (not legacy OAI), signing_behavior=always, sigv4
- viewer_protocol_policy = "redirect-to-https"
- S3 bucket policy scoped to specific CloudFront distribution ARN via Condition
- Full security headers: HSTS, X-Frame-Options DENY, CSP, XSS, Referrer-Policy, Content-Type-Options
- No hardcoded credentials or access keys anywhere
- OIDC used for GitHub Actions (no long-lived keys)
