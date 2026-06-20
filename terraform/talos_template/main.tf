locals {
  talos_version = element(data.talos_image_factory_versions.this.talos_versions, length(data.talos_image_factory_versions.this.talos_versions) - 1)
}

data "talos_image_factory_versions" "this" {
  filters = {
    stable_versions_only = true
  }
}

data "talos_image_factory_extensions_versions" "this" {
  talos_version = local.talos_version
  filters = {
    names = [
      "qemu-guest-agent"
    ]
  }
}

resource "talos_image_factory_schematic" "this" {
  schematic = yamlencode(
    {
      customization = {
        systemExtensions = {
          officialExtensions = data.talos_image_factory_extensions_versions.this.extensions_info.*.name
        }
      }
    }
  )
}

data "talos_image_factory_urls" "this" {
  talos_version = local.talos_version
  schematic_id  = talos_image_factory_schematic.this.id
  platform      = "nocloud"
}


resource "proxmox_download_file" "talos_nocloud_iso" {
  content_type = "iso"
  datastore_id = "local"
  file_name    = "talos-nocloud-amd64.iso"
  node_name    = "pve"
  url          = data.talos_image_factory_urls.this.urls.iso
}


resource "proxmox_virtual_environment_vm" "vm_template" {

  name      = var.template_config.name
  node_name = var.template_config.target_node
  template  = true

  agent {
    enabled = true
    timeout = "5m"
  }

  stop_on_destroy = true

  initialization {
    datastore_id = var.template_config.data_store

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }

  bios    = "ovmf"
  machine = "q35"

  efi_disk {
    datastore_id = var.template_config.data_store
    type         = "4m"
  }

  cpu {
    cores = var.template_config.cpu
    type  = "host"
  }

  memory {
    dedicated = var.template_config.memory
  }

  disk {
    datastore_id = var.template_config.data_store
    file_id      = proxmox_download_file.talos_nocloud_iso.id
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = 20
  }

  network_device {
    bridge = var.template_config.network_device
  }

  operating_system {
    type = "l26"
  }
}
