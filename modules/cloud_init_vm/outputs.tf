output "ipv4_address" {
  value       = proxmox_virtual_environment_vm.ubuntu_vm.ipv4_addresses
  description = "The private IP address of the VM"
}

output "vm_output_test" {
  value = proxmox_virtual_environment_vm.ubuntu_vm.name
}