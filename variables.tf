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

variable "template_config" {
  type = object({
    target_node    = string
    name           = string
    cpu            = number
    memory         = number
    network_device = string
    data_store     = string
  })
  description = "Desired config for template"
}