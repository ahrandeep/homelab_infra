#!/usr/bin/bash

# add secrets from .env to environmental variables
set -a
source .env
export PROXMOX_HOST=$(echo $PROXMOX_VE_ENDPOINT | sed -E -e 's/^.*:\/\///' -e 's/:.*$//')
export TALOSCONFIG=$(pwd)/terraform/talos_nodes/_out/talosconfig
export KUBECONFIG=$(pwd)/terraform/talos_nodes/_out/kubeconfig
set +a

# check that ssh key passphrase has been entered for ssh agent (prompt if not)
eval $(keychain --quiet --eval id_ed25519)

if [[ ! -L ./.git/hooks/pre-commit ]]; then
    if [[ -e ./.git/hooks/pre-commit ]]; then
        mv -f ./.git/hooks/pre-commit ./.git/hooks/pre-commit.old
        echo "Old pre-commit git hook renamed to pre-commit.old"
    fi
    ln -sf ../../git_hooks/pre-commit ./.git/hooks/pre-commit
    echo "pre-commit git hook symlink created"
fi