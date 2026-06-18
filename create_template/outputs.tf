output "vm_id" {
  value       = proxmox_virtual_environment_vm.vm_template.vm_id
  description = "VM ID of the template"
}

output "node_name" {
  value       = proxmox_virtual_environment_vm.vm_template.node_name
  description = "Node name of the template"
}

resource "local_file" "template_json" {
  depends_on = [proxmox_virtual_environment_vm.vm_template]
  content = jsonencode({
    "vm_id" : proxmox_virtual_environment_vm.vm_template.vm_id
    "node_name" : proxmox_virtual_environment_vm.vm_template.node_name
  })
  filename = "./template.json"
}