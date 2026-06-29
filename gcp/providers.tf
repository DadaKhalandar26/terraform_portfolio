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
  project                     = "project-b0cfd26d-ee51-44b4-982"
  region                      = "asia-south2"
  zone                        = "asia-south2-a"
  impersonate_service_account = "terraform-account@project-b0cfd26d-ee51-44b4-982.iam.gserviceaccount.com"
}