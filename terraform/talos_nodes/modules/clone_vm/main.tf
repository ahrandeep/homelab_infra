resource "proxmox_virtual_environment_vm" "vm" {
  node_name = var.target_node
  name      = var.name
  vm_id     = var.vm_id

  agent {
    enabled = true
    timeout = "5m"
    wait_for_ip {
      ipv4 = true
    }
  }

  stop_on_destroy = true

  clone {
    vm_id     = var.clone_vm_id
    full      = true
    retries   = 5
    node_name = var.clone_node_name
  }

  initialization {
    datastore_id = var.data_store

    ip_config {
      ipv4 {
        address = "${var.vm_ip}/24"
        gateway = var.gateway
      }
      ipv6 {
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

  tags = var.tags
}