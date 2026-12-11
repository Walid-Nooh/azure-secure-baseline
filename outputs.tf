output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "vnet_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.main.name
}

output "app_subnet_id" {
  description = "Resource ID of the app subnet"
  value       = azurerm_subnet.app.id
}

output "mgmt_subnet_id" {
  description = "Resource ID of the management subnet"
  value       = azurerm_subnet.mgmt.id
}
