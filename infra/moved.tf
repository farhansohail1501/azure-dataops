moved {
  from = azurerm_virtual_network.vnet
  to   = module.network.azurerm_virtual_network.vnet
}

moved {
  from = azurerm_subnet.web
  to   = module.network.azurerm_subnet.web
}

moved {
  from = azurerm_subnet.db
  to   = module.network.azurerm_subnet.db
}

moved {
  from = azurerm_subnet.snet-data
  to   = module.network.azurerm_subnet.data
}

moved {
  from = azurerm_network_security_group.web
  to   = module.network.azurerm_network_security_group.web
}

moved {
  from = azurerm_network_security_group.db
  to   = module.network.azurerm_network_security_group.db
}

moved {
  from = azurerm_subnet_network_security_group_association.web
  to   = module.network.azurerm_subnet_network_security_group_association.web
}

moved {
  from = azurerm_subnet_network_security_group_association.db
  to   = module.network.azurerm_subnet_network_security_group_association.db
}