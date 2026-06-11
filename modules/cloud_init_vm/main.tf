data "local_sensitive_file" "ssh_public_key" {
  filename = pathexpand("~/.ssh/id_ed25519.pub")
}

resource "proxmox_virtual_environment_file" "cloud_config" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = var.target_node

  source_raw {
    file_name = "${var.target_node}-${var.name}.cloud-config.yaml"
    data      = <<-EOF
    #cloud-config
    hostname: ${var.name}
    package_update: true
    package_upgrade: true
    packages:
      - qemu-guest-agent
    users:
      - default
      - name: ubuntu
        groups: sudo
        shell: /bin/bash
        ssh-authorized-keys:
          - "${trimspace(data.local_sensitive_file.ssh_public_key.content)}"
        sudo: ALL=(ALL) NOPASSWD:ALL
    runcmd:
      - systemctl enable qemu-guest-agent
      - reboot
    EOF
  }
}

resource "proxmox_virtual_environment_vm" "ubuntu_vm" {
  name      = var.name
  node_name = var.target_node

  agent {
    enabled = true
    timeout = "5m"
  }

  stop_on_destroy = true

  initialization {
    user_data_file_id = proxmox_virtual_environment_file.cloud_config.id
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
    import_from  = var.cloud_image_id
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