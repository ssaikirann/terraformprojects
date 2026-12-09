#!/usr/bin/env bash
set -euo pipefail

# Set the subscription ID for the Azure environment
export ARM_SUBSCRIPTION_ID="e2ce07b9-11b4-4c6f-a2ec-9e1511fb7ea5"

# Optional Terraform variables
# export TF_VAR_application_name="network"
# export TF_VAR_environment="dev"

# Backend configuration
BACKEND_RESOURCE_GROUP_NAME="rg-myapp-dev-0qfdjp"
BACKEND_STORAGE_ACCOUNT_NAME="st0qfdjp"
BACKEND_STORAGE_CONTAINER="tfstate"
BACKEND_KEY="terraform.tfstate"

# Initialize only when .terraform is not yet initialized
if [ ! -d ".terraform" ]; then
  terraform init \
    -backend-config="resource_group_name=${BACKEND_RESOURCE_GROUP_NAME}" \
    -backend-config="storage_account_name=${BACKEND_STORAGE_ACCOUNT_NAME}" \
    -backend-config="container_name=${BACKEND_STORAGE_CONTAINER}" \
    -backend-config="key=${BACKEND_KEY}"
fi

# Run the passed Terraform subcommand and arguments (e.g., ./run.sh plan)
terraform "$@"