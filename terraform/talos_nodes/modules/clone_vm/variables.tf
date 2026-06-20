variable "clone_vm_id" {
  type        = string
  description = "ID for the template to use for the VM"
}

variable "clone_node_name" {
  type        = string
  description = "Node where the cloud template is stored"
}

variable "target_node" {
  type        = string
  description = "Target Proxmox node name"
}

variable "name" {
  type        = string
  description = "VM name"
}

variable "vm_id" {
  type        = number
  description = "ID to register to VM"
}

variable "vm_ip" {
  type        = string
  description = "IP to register to VM"
}

variable "gateway" {
  type        = string
  description = "IP address for gateway"
}

variable "cpu" {
  type        = number
  description = "Number of CPU cores for VM"
}

variable "memory" {
  type        = number
  description = "Amount of dedicated memory for VM"
}

variable "network_device" {
  type        = string
  description = "Name of VM network device"
}

variable "data_store" {
  type        = string
  description = "Id for VM data store"
}

variable "tags" {
  type        = list(string)
  description = "Tags for VM"
}