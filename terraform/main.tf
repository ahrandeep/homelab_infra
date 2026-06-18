locals {
  # Convert from list to map for use with for_each
  target_servers = {
    for index, vm in var.target_servers :
    vm.name => vm
  }
}

module "cloud_init_vm" {
  for_each = local.target_servers

  source = "./modules/cloud_init_vm"

  cloud_template_vm_id     = var.template_info.vm_id
  cloud_template_node_name = var.template_info.node_name
  target_node              = each.value.target_node
  name                     = each.value.name
  cpu                      = each.value.cpu
  memory                   = each.value.memory
  network_device           = each.value.network_device
  data_store               = each.value.data_store
}


output "vm_ipv4_address" {
  depends_on = [module.cloud_init_vm]
  value = {
    for name, _ in local.target_servers :
    name => module.cloud_init_vm[name].ipv4_address
  }
  description = "Map of VM names and IP addresses"
}
