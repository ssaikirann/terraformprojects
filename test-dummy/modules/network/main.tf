locals {
  name_prefix = "${var.application_name}-${var.environment_name}"

  workload_subnets = {
    alpha   = cidrsubnet(var.base_address_space, 2, 0)
    beta    = cidrsubnet(var.base_address_space, 2, 1)
    charlie = cidrsubnet(var.base_address_space, 2, 2)
    delta   = cidrsubnet(var.base_address_space, 2, 3)
  }

  common_tags = merge(var.tags, {
    environment = var.environment_name
    managed_by  = "terraform"
  })
}

resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-${local.name_prefix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = [var.base_address_space, var.bastion_address_space]
  tags                = local.common_tags
}

resource "azurerm_subnet" "workload" {
  for_each = local.workload_subnets

  name                 = "subnet-${each.key}"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [each.value]
}

resource "azurerm_network_security_group" "remote_access" {
  name                = "nsg-remote-access-${local.name_prefix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.common_tags
}

resource "azurerm_network_security_rule" "allow_ssh" {
  name                        = "AllowSSH"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = var.ssh_source_cidr != null ? var.ssh_source_cidr : chomp(data.http.myip.response_body)
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.remote_access.name
}

resource "azurerm_subnet_network_security_group_association" "workload_nsg" {
  for_each = toset(var.nsg_associated_subnets)

  subnet_id                 = azurerm_subnet.workload[each.key].id
  network_security_group_id = azurerm_network_security_group.remote_access.id
}

resource "azurerm_public_ip" "vm" {
  name                = "pip-${var.vm_name}-${local.name_prefix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

resource "azurerm_network_interface" "vm" {
  name                = "nic-${var.vm_name}-${local.name_prefix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.common_tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.workload[var.vm_subnet_key].id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.enable_public_ip ? azurerm_public_ip.vm.id : null
  }
}