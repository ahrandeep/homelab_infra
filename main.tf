locals {
  # Convert from list to map for use with for_each
  target_servers = {
    for index, vm in var.target_servers :
    vm.name => vm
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

module "cloud_init_vm" {
  depends_on = [proxmox_download_file.ubuntu_cloud_image]
  for_each   = local.target_servers

  source = "./modules/cloud_init_vm"

  cloud_image_id = proxmox_download_file.ubuntu_cloud_image.id
  target_node    = each.value.target_node
  name           = each.value.name
  cpu            = each.value.cpu
  memory         = each.value.memory
  network_device = each.value.network_device
  data_store     = each.value.data_store
}


output "vm_ipv4_address" {
  value = {
    for name, _ in local.target_servers :
    name => module.cloud_init_vm[name].ipv4_address
  }
  description = "Map of VM names and IP addresses"
}