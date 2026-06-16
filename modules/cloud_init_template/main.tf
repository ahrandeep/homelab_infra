module "cloud_config" {
  source = "../cloud_config"

  target_node = var.target_node
  name        = var.name
}

resource "proxmox_download_file" "ubuntu_cloud_image" {
  content_type       = "import"
  datastore_id       = "local"
  file_name          = "resolute-server-cloudimg-amd64.img.qcow2"
  node_name          = "pve"
  url                = "https://cloud-images.ubuntu.com/resolute/current/resolute-server-cloudimg-amd64.img"
  checksum           = "dced94c031cc1f23dee14419a3723a5b110df9938de0ac31913a2bfd07c755b4"
  checksum_algorithm = "sha256"
}

resource "proxmox_virtual_environment_vm" "vm_template" {

  name      = var.name
  node_name = var.target_node
  template  = true
  started   = true

  agent {
    enabled = true
    timeout = "5m"
  }

  stop_on_destroy = true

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
    import_from  = proxmox_download_file.ubuntu_cloud_image.id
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