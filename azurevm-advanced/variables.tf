variable "application_name" {
  description = "The name of the application"
  type        = string
}

variable "environment_name" {
  description = "The environment (e.g., dev, prod)"
  type        = string
}


variable "primary_location" {
  description = "The primary location for the resources"
  type        = string
  default     = "East US"
}

variable "base_address_space" {
  description = "The base address space for the virtual network"
  type        = string
}

variable "bastion_address_space" {
  description = "The address space for the bastion subnet"
  type        = string
}

variable "remote_access_users" {
  description = "List of users allowed to access the bastion host"
  type        = list(string)
}