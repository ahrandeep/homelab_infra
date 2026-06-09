variable "node_name" {
  type        = string
  description = "Proxmox node name"
}

variable "vm_name" {
  type        = string
  description = "VM name"
}

variable "vm_cpu" {
  type        = number
  description = "Number of CPU cores for VM"
}

variable "vm_memory" {
  type        = number
  description = "Amount of dedicated memory for VM"
}

variable "vm_network_device" {
  type        = string
  description = "Name of VM network device"
}

variable "vm_data_store" {
  type        = string
  description = "Id for VM data store"
}
