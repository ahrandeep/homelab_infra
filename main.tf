locals {
  # Convert from list to map for use with for_each
  target_servers = {
    for index, vm in var.target_servers :
    vm.name => vm
  }
}

module "cloud_init_template" {
  source = "./modules/cloud_init_template"

  target_node    = var.template_config.target_node
  name           = var.template_config.name
  cpu            = var.template_config.cpu
  memory         = var.template_config.memory
  network_device = var.template_config.network_device
  data_store     = var.template_config.data_store
}

module "cloud_init_vm" {
  depends_on = [module.cloud_init_template]
  for_each   = local.target_servers

  source = "./modules/cloud_init_vm"

  cloud_template_vm_id     = module.cloud_init_template.vm_id
  cloud_template_node_name = module.cloud_init_template.node_name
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