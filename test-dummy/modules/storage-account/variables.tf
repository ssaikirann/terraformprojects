variable "name" {
  description = "Globally unique storage account name (3-24 lowercase letters and numbers only)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "Storage account name must be 3-24 characters of lowercase letters and numbers only."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group where the storage account will be created."
  type        = string
}

variable "location" {
  description = "Azure region for the storage account."
  type        = string
}

variable "account_tier" {
  description = "Performance tier (Standard or Premium)."
  type        = string
  default     = "Standard"
}

variable "account_replication_type" {
  description = "Replication type (LRS, GRS, RAGRS, ZRS, GZRS, RAGZRS)."
  type        = string
  default     = "LRS"
}

variable "account_kind" {
  description = "Storage account kind (StorageV2, BlockBlobStorage, FileStorage, etc.)."
  type        = string
  default     = "StorageV2"
}

variable "access_tier" {
  description = "Access tier for Blob/File/StorageV2 accounts (Hot or Cool)."
  type        = string
  default     = "Hot"
}

variable "shared_access_key_enabled" {
  description = "Whether shared access keys are permitted for the storage account."
  type        = bool
  default     = true
}

variable "container_names" {
  description = "Optional list of blob containers to create inside the storage account."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to resources created by this module."
  type        = map(string)
  default     = {}
}