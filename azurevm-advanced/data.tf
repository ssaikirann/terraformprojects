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

data "azurerm_client_config" "current" {
}

data "azurerm_storage_account" "sa" {
  name                = "st0qfdjp"
  resource_group_name = "rg-myapp-dev-0qfdjp"
}

data "azurerm_storage_container" "container" {
  name                 = "tfstate"
  storage_account_name = data.azurerm_storage_account.sa.name
}

data "azurerm_key_vault" "kv" {
  name                = "kv-myapp-dev-ztpkhd"
  resource_group_name = "rg-myapp-dev-ztpkhd"
}

data "http" "myip" {
  url = "https://api.ipify.org"
}

data "azuread_user" "remote_access_users" {
  for_each            = local.remote_access_users_map
  user_principal_name = each.key
}
