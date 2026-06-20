
output "vm_id" {
  value       = proxmox_virtual_environment_vm.vm_template.vm_id
  description = "VM ID of the template"
}

output "node_name" {
  value       = proxmox_virtual_environment_vm.vm_template.node_name
  description = "Node name of the template"
}

output "talos_version" {
  value       = local.talos_version
  description = "Version of TalosOS used in template"
}

resource "local_file" "template_tfvars" {
  depends_on = [proxmox_virtual_environment_vm.vm_template]
  content    = <<-EOF
    template_info = {
      vm_id : ${proxmox_virtual_environment_vm.vm_template.vm_id}
      node_name : "${proxmox_virtual_environment_vm.vm_template.node_name}"
      talos_version: "${local.talos_version}"
      talos_image: "${data.talos_image_factory_urls.this.urls.installer}"
    }
  EOF
  filename   = "../talos_nodes/template.auto.tfvars"
}