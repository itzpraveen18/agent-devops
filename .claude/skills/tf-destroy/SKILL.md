---
name: tf-destroy
description: Forcefully destroy ALL Terraform-managed AWS infrastructure including resources that require special handling. For decommissioning only.
allowed-tools: Bash, Read
disable-model-invocation: true
---

Forcefully destroy all AWS resources. Follow these steps in order:

## Step 1 — Init and List Resources

Run `cd terraform && terraform init -no-color`, then list all resources in state:

```
cd terraform && terraform state list
```

## Step 2 — Empty S3 Buckets (required before Terraform can delete them)

Get bucket names from state, then for each S3 bucket:

```
aws s3 rm s3://<bucket-name> --recursive
aws s3api delete-objects --bucket <bucket-name> \
  --delete "$(aws s3api list-object-versions --bucket <bucket-name> \
  --query '{Objects: Versions[].{Key:Key,VersionId:VersionId}}' \
  --output json)" 2>/dev/null || true
```

Also delete any delete markers:

```
aws s3api delete-objects --bucket <bucket-name> \
  --delete "$(aws s3api list-object-versions --bucket <bucket-name> \
  --query '{Objects: DeleteMarkers[].{Key:Key,VersionId:VersionId}}' \
  --output json)" 2>/dev/null || true
```

## Step 3 — Force Destroy Everything

```
cd terraform && terraform destroy -auto-approve -no-color
```

CloudFront distributions must be disabled before deletion — Terraform handles this automatically but it may take 10-15 minutes. Let it run.

## Step 4 — Verify Nothing Remains

```
cd terraform && terraform state list
```

If any resources remain stuck in state, force-remove them:

```
cd terraform && terraform destroy -auto-approve -refresh=false -no-color
```

## Step 5 — Report

- [ ] List all destroyed resources
- [ ] Confirm terraform state is empty
- [ ] Report any resources that failed and the reason

If anything still fails, do NOT retry in a loop. Show the error and wait for instructions.
