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