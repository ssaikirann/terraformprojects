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