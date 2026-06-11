locals {
  target_servers = {
    for index, vm in var.target_servers :
    vm.name => vm
  }
}

module "cloud_init_vm" {
  for_each = local.target_servers

  source = "./modules/cloud_init_vm"

  target_node    = each.value.target_node
  name           = each.value.name
  cpu            = each.value.cpu
  memory         = each.value.memory
  network_device = each.value.network_device
  data_store     = each.value.data_store
}


output "vm_ipv4_address" {
  value = [
    for name, _ in local.target_servers :
    module.cloud_init_vm[name].ipv4_address
  ]
}

output "vm_names_test" {
  value = [
    for name, _ in local.target_servers :
    module.cloud_init_vm[name].vm_output_test
  ]
}
