output "public_ip_addresses" {
  description = "Public IP addresses keyed by VM instance."
  value = {
    for key, public_ip in azurerm_public_ip.public_ip : key => public_ip.ip_address
  }
}
