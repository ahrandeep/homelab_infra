variable "cloud_image_id" {
  type        = string
  description = "ID for the cloud image to use for the VM"
}

variable "target_node" {
  type        = string
  description = "Target Proxmox node name"
}

variable "name" {
  type        = string
  description = "VM name"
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