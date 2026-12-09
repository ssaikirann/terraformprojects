variable "application_name" {
  type        = string
  description = "Short application identifier used in resource names."
}

variable "environment_name" {
  type        = string
  description = "Deployment environment (e.g., dev, test, prod)."
}

variable "base_address_space" {
  type        = string
  description = "Primary VNet CIDR block (must be large enough to slice into 4 /2-bit-shifted subnets)."
}

variable "bastion_address_space" {
  type        = string
  description = "CIDR block dedicated to AzureBastionSubnet (typically /26 or larger)."
}

variable "ssh_source_cidr" {
  type        = string
  default     = null
  description = "Optional CIDR or IP allowed for SSH (port 22). Falls back to data.http.myip when null."
}

variable "nsg_associated_subnets" {
  type        = list(string)
  default     = ["alpha"]
  description = "Workload subnet keys (alpha, beta, charlie, delta) to associate with the remote access NSG."
}

variable "vm_name" {
  type        = string
  default     = "vm1"
  description = "Base identifier for the VM's NIC and public IP."
}

variable "vm_subnet_key" {
  type        = string
  default     = "alpha"
  description = "Workload subnet key where the VM NIC is attached."

  validation {
    condition     = contains(["alpha", "beta", "charlie", "delta"], var.vm_subnet_key)
    error_message = "vm_subnet_key must be one of: alpha, beta, charlie, delta."
  }
}

variable "enable_public_ip" {
  type        = bool
  default     = true
  description = "Whether to attach a Standard static public IP to the VM NIC."
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Additional tags applied to taggable resources."
}