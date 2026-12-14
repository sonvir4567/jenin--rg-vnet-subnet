variable "location" {
  type        = string
  description = "Azure region for the dev resources."
  default     = "East US 2"
}

variable "admin_username" {
  type        = string
  description = "Linux VM administrator username."
  default     = "nextopsadmin"
}

variable "admin_password" {
  type        = string
  description = "Linux VM administrator password. Supply it securely at plan/apply time."
  sensitive   = true
}

variable "admin_ssh_source_cidr" {
  type        = string
  description = "Source CIDR allowed to connect to the VM over SSH. Use your public IP with /32."
}
