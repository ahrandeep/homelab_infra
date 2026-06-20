locals {
  vm_ips = {
    controlplane = [
      for vm in local.nodes :
      module.clone_vm[vm.vm_id].ipv4_address
      if vm.node_type == "controlplane"
    ]
    worker = [
      for vm in local.nodes :
      module.clone_vm[vm.vm_id].ipv4_address
      if vm.node_type == "worker"
    ]
  }
  fast_ips = {
    controlplane = [
      for i in range(var.target_cluster.nodes.controlplane.count) :
      "${var.target_cluster.networking.ipv4.subnet_prefix}.${var.target_cluster.nodes.controlplane.start + i}"
    ]
    worker = [
      for i in range(var.target_cluster.nodes.worker.count) :
      "${var.target_cluster.networking.ipv4.subnet_prefix}.${var.target_cluster.nodes.worker.start + i}"
    ]
  }
  flat_ips = flatten([
    for node_type, ip_list in local.fast_ips :
    ip_list
  ])
}

output "vm_ipv4_address" {
  depends_on  = [module.clone_vm]
  value       = local.vm_ips
  description = "Map of VM names and IP addresses"
}