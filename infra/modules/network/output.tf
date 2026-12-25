output "vnet_id" {
  description = "ID of the VNet"
  value       = azurerm_virtual_network.vnet.id
}

output "vnet_name" {
  description = "Name of the VNet"
  value       = azurerm_virtual_network.vnet.name
}

output "subnet_ids" {
  description = "IDs of the subnets"
  value = {
    web  = azurerm_subnet.web.id
    db   = azurerm_subnet.db.id
    data = azurerm_subnet.data.id
  }
}