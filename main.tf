module "cloud_init_vm" {
  source = "./modules/cloud_init_vm"

  node_name         = var.proxmox_node_name
  vm_name           = "test"
  vm_cpu            = 2
  vm_memory         = 2048
  vm_network_device = "vmbr0"
  vm_data_store     = var.proxmox_data_store
}


output "vm_ipv4_address" {
  value = module.cloud_init_vm.vm_ipv4_address
}
