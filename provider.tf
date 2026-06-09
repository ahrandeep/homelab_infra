terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.108.0"
    }
  }
}

provider "proxmox" {
    # Config set via Environment Variables
    #PROXMOX_VE_ENDPOINT
    #PROXMOX_VE_API_TOKEN
    #PROXMOX_VE_INSECURE
    #PROXMOX_VE_SSH_AGENT
    #PROXMOX_VE_SSH_USERNAME
    #PROXMOX_VE_SSH_PRIVATE_KEY
}