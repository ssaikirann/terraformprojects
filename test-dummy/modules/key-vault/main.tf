resource "azurerm_key_vault" "kv" {
  name                      = var.key_vault_name
  location                  = azurerm_resource_group.rg.location
  resource_group_name       = azurerm_resource_group.rg.name
  tenant_id                 = data.azurerm_client_config.current.tenant_id
  sku_name                  = "standard"
  enable_rbac_authorization = true
}

resource "azurerm_role_assignment" "kv_role_assignment" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = var.principal_id != null ? var.principal_id : data.azurerm_client_config.current.object_id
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

  depends_on = [azurerm_role_assignment.kv_role_assignment]
}

resource "azurerm_key_vault_secret" "ssh_public_key" {
  name         = "ssh-public-key"
  value        = tls_private_key.ssh_key.public_key_openssh
  key_vault_id = data.azurerm_key_vault.kv.id

  depends_on = [azurerm_role_assignment.kv_role_assignment]
}