output "vm_public_ip_addresses" {
  description = "Public IP addresses assigned to the dev virtual machines."
  value       = module.vm.public_ip_addresses
}
