# Loaded from terraform.tfvars
variable "target_servers" {
  type = list(object({
    target_node    = string
    name           = string
    cpu            = number
    memory         = number
    network_device = string
    data_store     = string
  }))
  description = "List of VMs to create with desired config"
}

variable "template_info" {
  type = object({
    vm_id     = number
    node_name = string
  })
  description = "VM ID & node name of the template used to generate nodes"
}