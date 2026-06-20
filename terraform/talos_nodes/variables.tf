# Loaded from terraform.tfvars
variable "target_cluster" {
  type = object({
    cluster_name = string
    target_node  = string
    networking = object({
      assign_vlan = optional(bool, false)
      vlan_id     = optional(number, null)
      vland_name  = optional(string, null)
      ipv4 = object({
        subnet_prefix = string
        gateway       = string
      })
    })
    nodes = map(object({
      count          = number
      start          = number
      cpu            = number
      memory         = number
      network_device = string
      data_store     = string
      tags           = optional(list(string), [])
    }))
  })
  description = "Config for desired cluster"
}

variable "template_info" {
  type = object({
    vm_id         = number
    node_name     = string
    talos_version = string
    talos_image   = string
  })
  description = "VM ID, node name and talos version of the template used to generate nodes"
}