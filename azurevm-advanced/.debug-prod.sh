# Set the subscription ID for the Azure environment
export ARM_SUBSCRIPTION_ID="your-subscription-id"

# Set the application/ environment
export TF_VAR_application_name="network"
export TF_VAR_environment="prod"

# Set the backend
export BACKEND_RESOURCE_GROUP_NAME="your-resource-group-name"
export BACKEND_STORAGE_ACCOUNT_NAME="your-storage-account-name"
export BACKEND_STORAGE_CONTAINER="your-container-name"
export BACKEND__KEY=$TF_VAR_application_name-$TF_VAR_environment/terraform.tfstate

# Run terraform
terraform init -backend-config="resource_group_name=$BACKEND_RESOURCE_GROUP_NAME" \
               -backend-config="storage_account_name=$BACKEND_STORAGE_ACCOUNT_NAME" \
               -backend-config="container_name=$BACKEND_STORAGE_CONTAINER" \
               -backend-config="key=$BACKEND__KEY"

terraform $*

# Clean up the local Environment
rm -rf .terraform 