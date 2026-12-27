output "storage_account_name" {
  value = azurerm_storage_account.datalake.name
}

output "key_vault_name" {
  value = azurerm_key_vault.kv.name
}

output "access_connector_id" {
  value = azurerm_databricks_access_connector.connector.id
}

output "workspace_url" {
  value = azurerm_databricks_workspace.dbw.workspace_url
}

output "key_vault_id" {
  value = azurerm_key_vault.kv.id
}

output "key_vault_uri" {
  value = azurerm_key_vault.kv.vault_uri
}