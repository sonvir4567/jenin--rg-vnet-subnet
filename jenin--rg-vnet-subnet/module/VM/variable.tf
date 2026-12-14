variable "vm" {
  type = map(object({
    name                         = string
    resource_group_name          = string
    subnet_name                  = string
    virtual_network_name         = string
    network_interface_name       = string
    network_security_group_name  = string
    public_ip_name               = string
    admin_ssh_source_cidr        = string
    size                         = string
    admin_username               = string
    os_disk_name                 = string
    os_disk_storage_account_type = string
    source_image_publisher       = string
    source_image_offer           = string
    source_image_sku             = string
    source_image_version         = string
  }))
}

variable "admin_password" {
  type      = map(string)
  sensitive = true
}