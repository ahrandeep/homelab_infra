data "local_sensitive_file" "ssh_public_key" {
  filename = pathexpand("~/.ssh/id_ed25519.pub")
}

resource "proxmox_virtual_environment_file" "cloud_config" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = var.template_config.target_node

  source_raw {
    file_name = "${var.template_config.target_node}-${var.template_config.name}.cloud-config.yaml"
    data      = <<-EOF
    #cloud-config
    package_update: true
    package_upgrade: true
    packages:
      - qemu-guest-agent
      - cloud-init
    users:
      - default
      - name: ubuntu
        groups: sudo
        shell: /bin/bash
        ssh-authorized-keys:
          - ${trimspace(data.local_sensitive_file.ssh_public_key.content)}
        sudo: ALL=(ALL) NOPASSWD:ALL
    runcmd:
      - systemctl enable qemu-guest-agent
      - reboot
    EOF
  }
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

  name      = var.template_config.name
  node_name = var.template_config.target_node
  started   = true

  agent {
    enabled = true
    timeout = "5m"
  }

  stop_on_destroy = true

  initialization {
    user_data_file_id = proxmox_virtual_environment_file.cloud_config.id
    datastore_id      = var.template_config.data_store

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
    import_from  = proxmox_download_file.ubuntu_cloud_image.id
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