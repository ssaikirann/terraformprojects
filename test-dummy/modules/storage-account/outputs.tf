# output "id" {
#   description = "The ID of the storage account."
#   value       = azurerm_storage_account.this.id
# }

# output "name" {
#   description = "The name of the storage account."
#   value       = azurerm_storage_account.this.name
# }

# output "primary_blob_endpoint" {
#   description = "The endpoint URL for blob storage in the primary location."
#   value       = azurerm_storage_account.this.primary_blob_endpoint
# }

# output "container_ids" {
#   description = "Map of created blob container names to their IDs."
#   value       = { for k, v in azurerm_storage_container.containers : k => v.id }
# }