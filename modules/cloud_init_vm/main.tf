module "cloud_config" {
  source = "../cloud_config"

  name        = var.name
  target_node = var.target_node
}

resource "proxmox_virtual_environment_vm" "vm" {
  name      = var.name
  node_name = var.target_node

  agent {
    enabled = true
    timeout = "5m"
  }

  stop_on_destroy = true

  clone {
    vm_id     = var.cloud_template_vm_id
    full      = true
    retries   = 5
    node_name = var.cloud_template_node_name
  }

  initialization {
    user_data_file_id = module.cloud_config.cloud_config_id
    datastore_id      = var.data_store

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }

  bios    = "ovmf"
  machine = "q35"

  efi_disk {
    datastore_id = var.data_store
    type         = "4m"
  }

  cpu {
    cores = var.cpu
    type  = "host"
  }

  memory {
    dedicated = var.memory
  }

  disk {
    datastore_id = var.data_store
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = 20
  }

  network_device {
    bridge = var.network_device
  }

  operating_system {
    type = "l26"
  }
}