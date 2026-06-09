#!/usr/bin/bash

# add secrets from .env to environmental variables
set -a
source .env
set +a

# check that ssh key passphrase has been entered (prompt if not)
eval $(keychain --quiet --eval id_ed25519)

tofu init