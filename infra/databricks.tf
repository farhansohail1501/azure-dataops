resource "databricks_cluster_policy" "small" {
  count = var.deploy_data ? 1 : 0
  name  = "small-clusters-${var.env}"

  definition = jsonencode({
    "autotermination_minutes" = {
      type         = "range"
      maxValue     = 30
      defaultValue = 20
    }
    "num_workers" = {
      type     = "range"
      maxValue = 2
    }
    "custom_tags.owner" = {
      type  = "fixed"
      value = "dataops"
    }
  })
}

resource "azurerm_role_assignment" "databricks_kv" {
  count                = var.deploy_data ? 1 : 0
  scope                = module.data[0].key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = var.databricks_app_object_id
}

resource "databricks_secret_scope" "kv" {
  count        = var.deploy_data ? 1 : 0
  name         = "kv-dataops-${var.env}"
  backend_type = "AZURE_KEYVAULT"

  keyvault_metadata {
    resource_id = module.data[0].key_vault_id
    dns_name    = module.data[0].key_vault_uri
  }
}