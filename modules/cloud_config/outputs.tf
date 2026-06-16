output "cloud_config_id" {
  value       = proxmox_virtual_environment_file.cloud_config.id
  description = "ID for generated cloud_config_file"
}