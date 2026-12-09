resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

locals {
  environment_prefix = "${var.application_name}-${var.environment_name}-${random_string.suffix.result}"
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-${var.application_name}-${var.environment_name}-${random_string.suffix.result}"
  location = var.primary_location
}

# resource "azurerm_storage_account" "sa" {
#   name                     = "st${random_string.suffix.result}"
#   resource_group_name      = azurerm_resource_group.rg.name
#   location                 = azurerm_resource_group.rg.location
#   account_tier             = "Standard"
#   account_replication_type = "LRS"
# }

# resource "azurerm_storage_container" "container" {
#   name                  = "tfstate"
#   storage_account_name  = azurerm_storage_account.sa.name
#   container_access_type = "private"
# }

# resource "azurerm_key_vault" "kv" {
#   name                        = "kv-${var.application_name}-${var.environment_name}-${random_string.suffix.result}"
#   location                    = azurerm_resource_group.rg.location
#   resource_group_name         = azurerm_resource_group.rg.name
#   tenant_id                   = data.azurerm_client_config.current.tenant_id
#   sku_name                    = "standard"
#   enable_rbac_authorization      = true
# }

# resource "azurerm_role_assignment" "kv_role_assignment" {
#   scope                = azurerm_key_vault.kv.id
#   role_definition_name = "Key Vault Administrator"
#   principal_id         = "37b12504-6471-4188-98f4-f169cda2ee02"#data.azurerm_client_config.current.object_id
# }

resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-${var.application_name}-${var.environment_name}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = [var.base_address_space, var.bastion_address_space]
}

locals {
  alpha_address_space   = cidrsubnet(var.base_address_space, 2, 0)
  beta_address_space    = cidrsubnet(var.base_address_space, 2, 1)
  charlie_address_space = cidrsubnet(var.base_address_space, 2, 2)
  delta_address_space   = cidrsubnet(var.base_address_space, 2, 3)
  bastion_address_space = var.bastion_address_space

}
#Subnet configurations for the VM
resource "azurerm_subnet" "alpha" {
  name                 = "subnet-alpha"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [local.alpha_address_space]
}

resource "azurerm_subnet" "beta" {
  name                 = "subnet-beta"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [local.beta_address_space]
}

resource "azurerm_subnet" "charlie" {
  name                 = "subnet-charlie"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [local.charlie_address_space]
}

resource "azurerm_subnet" "delta" {
  name                 = "subnet-delta"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [local.delta_address_space]
}
#Subnet configuration for the Bastion Host
resource "azurerm_subnet" "bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [local.bastion_address_space]
}

#NSG configuration for the VM
resource "azurerm_network_security_group" "remote_access" {
  name                = "nsg-remote-access"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "AllowSSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = chomp(data.http.myip.response_body)
    destination_address_prefix = "*"
  }
}
#NSG association with the VM subnet Alpha
resource "azurerm_subnet_network_security_group_association" "alpha_nsg_association" {
  subnet_id                 = azurerm_subnet.alpha.id
  network_security_group_id = azurerm_network_security_group.remote_access.id
}

resource "azurerm_public_ip" "vm_public_ip" {
  name                = "pip-vm1"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "nic" {
  name                = "nic-vm1"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "public"
    subnet_id                     = azurerm_subnet.alpha.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_public_ip.id
  }
}

#Bastion Host configuration
resource "azurerm_public_ip" "bastion" {
  name                = "pip-bastion"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_bastion_host" "bastion" {
  name                = "bastion-${var.application_name}-${var.environment_name}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                 = "bastion-ip-configuration"
    subnet_id            = azurerm_subnet.bastion.id
    public_ip_address_id = azurerm_public_ip.bastion.id
  }
}
#Generating SSH keys
resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}
#Storing the SSH keys in Azure Key Vault
resource "azurerm_key_vault_secret" "ssh_private_key" {
  name         = "ssh-private-key"
  value        = tls_private_key.ssh_key.private_key_pem
  key_vault_id = data.azurerm_key_vault.kv.id
}

resource "azurerm_key_vault_secret" "ssh_public_key" {
  name         = "ssh-public-key"
  value        = tls_private_key.ssh_key.public_key_openssh
  key_vault_id = data.azurerm_key_vault.kv.id
}

#Storing the SSH keys locally

# resource "local_file" "ssh_private_key" {
#   content         = tls_private_key.ssh_key.private_key_pem
#   filename        = "${path.module}/ssh_keys/id_rsa"
#   file_permission = "0600"
# }

# resource "local_file" "ssh_public_key" {
#   content         = tls_private_key.ssh_key.public_key_openssh
#   filename        = "${path.module}/ssh_keys/id_rsa.pub"
#   file_permission = "0644"
# }

#Provisioning the Linux VM
resource "azurerm_linux_virtual_machine" "vm" {
  name                = "vm1"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = "Standard_D2as_v4"
  admin_username      = "azureuser"
  network_interface_ids = [
    azurerm_network_interface.nic.id,
  ]

  lifecycle {
    ignore_changes = [
      vm_agent_platform_updates_enabled
    ]
  }

  identity {
    type = "SystemAssigned"
  }

  admin_ssh_key {
    username   = "azureuser"
    public_key = tls_private_key.ssh_key.public_key_openssh
  }


  os_disk {
    name                 = "osdisk-vm1"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "RedHat"
    offer     = "RHEL"
    sku       = "810-gen2"
    version   = "latest"
  }
}

#Custom script extension to enable AAD SSH login on the Linux VM
resource "azurerm_virtual_machine_extension" "aadsshlogin" {
  name                       = "aadsshlogin"
  virtual_machine_id         = azurerm_linux_virtual_machine.vm.id
  publisher                  = "Microsoft.Azure.ActiveDirectory"
  type                       = "AADSSHLoginForLinux"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
}

#Set role assignment for the VM's managed identity to access
resource "azurerm_role_assignment" "entra_id_user_login" {
  scope                = azurerm_linux_virtual_machine.vm.id
  role_definition_name = "Virtual Machine User Login"
  principal_id         = azuread_group.remote_access_users.object_id
}



resource "azuread_group" "remote_access_users" {
  display_name     = "remote-access-users"
  owners           = [data.azurerm_client_config.current.object_id]
  security_enabled = true
}

locals {
  remote_access_users_map = { for idx, element in var.remote_access_users : element => idx }
}

resource "azuread_group_member" "remote_access_users_membership" {
  for_each         = local.remote_access_users_map
  group_object_id  = azuread_group.remote_access_users.object_id
  member_object_id = data.azuread_user.remote_access_users[each.key].object_id
}