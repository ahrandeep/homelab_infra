#!/usr/bin/bash

tofu init
tofu plan
tofu apply

if [[ ! -f "template.json" ]]; then
    echo "ERROR: Terraform apply failed. No template.json generated"
    exit 1
fi

vm_id=$(grep -oE '"vm_id":[^,]+' template.json | sed -E 's/[^0-9]//g')
node_name=$(grep -oE '"node_name":[^,]+' template.json | grep -oE '"[^"]+"' | tail -1)

if [[ -z $vm_id ]]; then
    echo "ERROR: Unable to retrieve vm_id while trying to create template"
    exit 1
elif [[ ${#vm_id} -gt 4 ]]; then
    echo "ERROR: vm_id is too long"
    echo "vm_id: $vm_id"
    exit 1
elif [[ -z $node_name ]]; then
    echo "ERROR: Unable to retrieve node_name while trying to create template"
    exit 1
fi

echo "Creating template.auto.tfvars with new vm_id and node_name"

cat <<EOF > ../terraform/template.auto.tfvars
template_info = {
  vm_id = $vm_id
  node_name = $node_name
}
EOF

echo "Cleaning up cloud-init config and converting to template..."

# cloud-init clean executed in VM to remove machine-id for cloned VMs to generate their own
ssh "$PROXMOX_VE_SSH_USERNAME"@"$PROXMOX_HOST" "
    sudo qm guest exec $vm_id -- /bin/sh -c 'cloud-init clean --logs --machine-id'
    sudo qm shutdown $vm_id
    sudo qm template $vm_id
" > /dev/null

echo "Template created - vm_id = $vm_id"