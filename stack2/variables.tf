variable "aurora_arn" {
	description = "ARN of the Aurora cluster (from stack1 outputs)"
	type        = string
}

variable "aurora_endpoint" {
	description = "Aurora cluster endpoint (from stack1 outputs)"
	type        = string
}

variable "aurora_secret_arn" {
	description = "ARN of the Secrets Manager secret with Aurora credentials"
	type        = string
}

variable "s3_bucket_arn" {
	description = "ARN of the S3 bucket used by the knowledge base (from stack1 outputs)"
	type        = string
}

// Optional: you can set defaults here, or provide these values via
// - command line: terraform apply -var='aurora_arn=...'
// - environment: export TF_VAR_aurora_arn=... (same for others)
// - tfvars file
