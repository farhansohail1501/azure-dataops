data "azurerm_client_config" "current" {}

resource "azurerm_storage_account" "datalake" {
  name                     = "stdataops${var.env}${var.suffix}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  is_hns_enabled           = true
  tags                     = var.tags

}

resource "azurerm_storage_container" "layers" {
  for_each           = toset(["bronze", "silver", "gold"])
  name               = each.key
  storage_account_id = azurerm_storage_account.datalake.id
}

resource "azurerm_key_vault" "kv" {
  name                       = "kv-dataops-${var.env}-${var.suffix}"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  soft_delete_retention_days = 7
  purge_protection_enabled   = false
  tags                       = var.tags

}

resource "azurerm_databricks_access_connector" "connector" {
  name                = "ac-dataops-${var.env}"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags


  identity {
    type = "SystemAssigned"
  }
}

resource "azurerm_role_assignment" "connector_storage" {
  scope                = azurerm_storage_account.datalake.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_databricks_access_connector.connector.identity[0].principal_id
}

resource "azurerm_databricks_workspace" "dbw" {
  name                        = "dbw-dataops-${var.env}"
  resource_group_name         = var.resource_group_name
  location                    = var.location
  sku                         = "premium"
  managed_resource_group_name = "rg-dataops-${var.env}-dbw-managed"
  tags                        = var.tags

}
