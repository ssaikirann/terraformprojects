resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

module "key_vault" {
  source = "./modules/key-vault"

  name                = var.key_vault_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"

  rbac_authorization_enabled = true
  role_definition_name       = "Key Vault Administrator"
  principal_id               = var.kv_admin_principal_id
  ssh_algorithm              = "RSA"
  ssh_rsa_bits               = 4096

  tags = {
    environment = var.environment_name
    managed_by  = "terraform"
  }
}

module "storage" {
  source = "./modules/storage-account"

  name                     = var.storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  container_names          = ["app-data", "backups"]
}

