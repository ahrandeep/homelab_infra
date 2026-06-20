locals {
  nodes = flatten([
    for node_type, node_config in var.target_cluster.nodes : [
      for i in range(node_config.count) : {
        cluster_name   = var.target_cluster.cluster_name
        target_node    = var.target_cluster.target_node
        node_type      = node_type
        index          = i
        name           = "${var.target_cluster.cluster_name}-${node_config.start + i}"
        vm_id          = tonumber("${node_config.start + i}")
        vm_ip          = "${var.target_cluster.networking.ipv4.subnet_prefix}.${node_config.start + i}"
        cpu            = node_config.cpu
        memory         = node_config.memory
        network_device = node_config.network_device
        data_store     = node_config.data_store
        tags           = node_config.tags
      }
    ]
  ])
}

module "clone_vm" {
  for_each = {
    for node in local.nodes : node.vm_id => node
  }

  source = "./modules/clone_vm"

  clone_vm_id     = var.template_info.vm_id
  clone_node_name = var.template_info.node_name
  target_node     = each.value.target_node
  name            = each.value.name
  vm_id           = each.value.vm_id
  vm_ip           = each.value.vm_ip
  gateway         = var.target_cluster.networking.ipv4.gateway
  cpu             = each.value.cpu
  memory          = each.value.memory
  network_device  = each.value.network_device
  data_store      = each.value.data_store
  tags            = each.value.tags
}