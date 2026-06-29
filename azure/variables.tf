variable "subscription_id" {
  description = "Azure subscription_id"
  type        = string
  sensitive   = true
}

variable "vm_admin_username" {
  description = "Azure vm_admin_username"
  type        = string
  sensitive   = true
}

variable "vm_admin_password" {
  description = "Azure vm_admin_password"
  type        = string
  sensitive   = true
}