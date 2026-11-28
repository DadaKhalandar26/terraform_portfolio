terraform {
  required_version = ">=1.12.2"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">=7.38.0"
    }
  }
}

provider "google" {
  project                     = var.project_id
  region                      = var.region
  zone                        = var.zone
  impersonate_service_account = var.impersonate_service_account
}