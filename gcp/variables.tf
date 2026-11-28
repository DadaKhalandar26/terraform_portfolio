variable "project_id" {
  description = "GCP project ID to deploy into"
  type        = string
}

variable "impersonate_service_account" {
  description = "Service account email Terraform impersonates (no key file needed)"
  type        = string
}

variable "region" {
  description = "Default GCP region"
  type        = string
  default     = "asia-south2"
}

variable "zone" {
  description = "Default GCP zone"
  type        = string
  default     = "asia-south2-a"
}
