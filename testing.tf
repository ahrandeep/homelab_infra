resource "proxmox_virtual_environment_vm" "ubuntu_template" {
  name      = "ubuntu-template"
  node_name = var.proxmox_node_name

  template = true
  started  = false

  machine     = "q35"
  bios        = "ovmf"
  description = "Managed by Terraform"

  cpu {
    cores = 2
  }

  memory {
    dedicated = 2048
  }

  efi_disk {
    datastore_id = var.proxmox_data_store
    type         = "4m"
  }

  disk {
    datastore_id = var.proxmox_data_store
    file_id      = proxmox_download_file.ubuntu_cloud_image.id
    interface    = "virtio0"
    iothread     = true
    discard      = "on"
    size         = 20
  }

  initialization {
    datastore_id = var.proxmox_data_store
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

  }

  network_device {
    bridge = "vmbr0"
  }

}

resource "proxmox_download_file" "ubuntu_cloud_image" {
  content_type       = "iso"
  datastore_id       = "local"
  file_name          = "resolute-server-cloudimg-amd64.img"
  node_name          = var.proxmox_node_name
  url                = "https://cloud-images.ubuntu.com/resolute/current/resolute-server-cloudimg-amd64.img"
  checksum           = "dced94c031cc1f23dee14419a3723a5b110df9938de0ac31913a2bfd07c755b4"
  checksum_algorithm = "sha256"
}

