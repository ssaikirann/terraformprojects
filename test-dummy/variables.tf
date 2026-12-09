variable "environment_name" {
  description = "The environment (e.g., dev, prod)"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
}

variable "location" {
  description = "The primary location for the resources"
  type        = string
  default     = "East US"
}

variable "storage_account_name" {
  description = "The name of the storage account"
  type        = string
}

variable "key_vault_name" {
  description = "Name of the Azure Key Vault (3-24 alphanumeric characters and hyphens)."
  type        = string
}

variable "kv_admin_principal_id" {
  description = "Object ID of the principal assigned the Key Vault Administrator role."
  type        = string
  default     = null
}

variable "environment_name" {
  description = "Deployment environment name (e.g., dev, test, prod) used for tagging."
  type        = string
}
