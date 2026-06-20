
output "kubeconfig" {
  description = "Kubernetes configuration for cluster access"
  value       = resource.talos_cluster_kubeconfig.this.kubeconfig_raw
  sensitive   = true
}

output "talosconfig" {
  description = "Talos client configuration"
  value       = data.talos_client_configuration.this.talos_config
  sensitive   = true
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint"
  value       = local.fast_ips["controlplane"][0]
}

output "controlplane_nodes" {
  description = "Control plane node IPs"
  value       = local.fast_ips["controlplane"]
}

output "worker_nodes" {
  description = "Worker node IPs"
  value       = local.fast_ips["worker"]
}

resource "local_file" "talosconfig_file" {
  content  = data.talos_client_configuration.this.talos_config
  filename = "./_out/talosconfig"
}

resource "local_file" "kubeconfig_file" {
  content  = resource.talos_cluster_kubeconfig.this.kubeconfig_raw
  filename = "./_out/kubeconfig"
}