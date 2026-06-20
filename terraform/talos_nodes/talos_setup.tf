resource "talos_machine_secrets" "this" {
  talos_version = var.template_info.talos_version
}

data "talos_client_configuration" "this" {
  cluster_name         = var.target_cluster.cluster_name
  client_configuration = talos_machine_secrets.this.client_configuration
  endpoints            = [local.fast_ips["controlplane"][0]]
  nodes                = local.flat_ips
}

data "talos_machine_configuration" "controlplane" {
  cluster_name     = var.target_cluster.cluster_name
  machine_type     = "controlplane"
  cluster_endpoint = "https://${local.fast_ips["controlplane"][0]}:6443"
  machine_secrets  = talos_machine_secrets.this.machine_secrets
  talos_version    = var.template_info.talos_version

  config_patches = [
    yamlencode({
      machine = {
        install = {
          disk  = "/dev/vda"
          image = var.template_info.talos_image
        }
      }
    })
  ]
}

data "talos_machine_configuration" "worker" {
  cluster_name     = var.target_cluster.cluster_name
  machine_type     = "worker"
  cluster_endpoint = "https://${local.fast_ips["controlplane"][0]}:6443"
  machine_secrets  = talos_machine_secrets.this.machine_secrets
  talos_version    = var.template_info.talos_version

  config_patches = [
    yamlencode({
      machine = {
        install = {
          disk  = "/dev/vda"
          image = var.template_info.talos_image
        }
      }
    })
  ]
}

resource "talos_machine_configuration_apply" "controlplane" {
  depends_on = [module.clone_vm]
  for_each   = toset(local.fast_ips["controlplane"])

  client_configuration        = talos_machine_secrets.this.client_configuration
  machine_configuration_input = data.talos_machine_configuration.controlplane.machine_configuration
  node                        = each.key
}

resource "talos_machine_configuration_apply" "worker" {
  depends_on = [module.clone_vm]
  for_each   = toset(local.fast_ips["worker"])

  client_configuration        = talos_machine_secrets.this.client_configuration
  machine_configuration_input = data.talos_machine_configuration.worker.machine_configuration
  node                        = each.key
}

resource "talos_machine_bootstrap" "this" {
  depends_on = [
    talos_machine_configuration_apply.controlplane,
    talos_machine_configuration_apply.worker
  ]

  client_configuration = talos_machine_secrets.this.client_configuration
  node                 = local.fast_ips["controlplane"][0]
}

resource "talos_cluster_kubeconfig" "this" {
  depends_on = [talos_machine_bootstrap.this]

  client_configuration = talos_machine_secrets.this.client_configuration
  node                 = local.fast_ips["controlplane"][0]
}