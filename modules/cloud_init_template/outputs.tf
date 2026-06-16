output "vm_id" {
  value       = proxmox_virtual_environment_vm.vm_template.vm_id
  description = "VM ID of the template"
}

output "node_name" {
  value       = proxmox_virtual_environment_vm.vm_template.node_name
  description = "Node name of the template"
}