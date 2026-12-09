variable "key_vault_name" {
  description = "Name of the Azure Key Vault (3-24 alphanumeric characters and hyphens)."
  type        = string
}

variable "principal_id" {
  description = "Object ID of the principal receiving the Key Vault role assignment. Defaults to the current client object ID when null."
  type        = string
  default     = null
}