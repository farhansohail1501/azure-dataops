resource "azurerm_consumption_budget_resource_group" "budget" {
  count             = var.deploy_data ? 1 : 0
  name              = "budget-dataops-${var.env}"
  resource_group_id = data.azurerm_resource_group.rg.id
  amount            = 15
  time_grain        = "Monthly"

  time_period {
    start_date = "2026-12-01T00:00:00Z"
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    contact_emails = [var.alert_email]
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThan"
    threshold_type = "Forecasted"
    contact_emails = [var.alert_email]
  }
}