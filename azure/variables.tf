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

variable "images" {
  description = "Reusable image catalog, referenced by friendly key"
  type = map(object({
    publisher = string
    offer     = string
    sku       = string
    version   = optional(string, "latest")
  }))
  default = {
    ubuntu_2404 = {
      publisher = "Canonical"
      offer     = "ubuntu-24_04-lts"
      sku       = "server" # Gen2; use "server-gen1" for Gen1
    }
    ubuntu_2204 = {
      publisher = "Canonical"
      offer     = "0001-com-ubuntu-server-jammy"
      sku       = "22_04-lts-gen2"
    }
    windows_2022 = {
      publisher = "MicrosoftWindowsServer"
      offer     = "WindowsServer"
      sku       = "2022-datacenter-g2"
    }
    rhel_9 = {
      publisher = "RedHat"
      offer     = "RHEL"
      sku       = "9-lvm-gen2"
    }
  }
}

variable "vm_sizes" {
  description = "Named size presets, so sizes aren't hardcoded either"
  type        = map(string)
  default = {
    small  = "Standard_B2s"
    medium = "Standard_DS1_v2"
    large  = "Standard_D2s_v3"
  }
}

variable "ip_address_allocation" {
  description = "IP address allocation type static or dynmic"
  type        = list(string)
  default     = ["Dynamic", "Static"]
}

variable "storage_name" {
  description = "storage_name"
  type        = string
}

variable "admin_source_cidrs" {
  description = "Public CIDRs allowed to RDP to VM1, e.g. [\"203.0.113.10/32\"]. Never use 0.0.0.0/0."
  type        = list(string)

  validation {
    condition = length(var.admin_source_cidrs) > 0 && alltrue([
      for c in var.admin_source_cidrs : can(cidrhost(c, 0)) && c != "0.0.0.0/0" && c != "*"
    ])
    error_message = "admin_source_cidrs must be one or more valid CIDRs and must not be 0.0.0.0/0."
  }
}