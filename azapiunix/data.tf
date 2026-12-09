data "azapi_client_config" "current" {}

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