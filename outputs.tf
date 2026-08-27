output "resource_group_name" {
  value = azurerm_resource_group.this.name
}

output "controller_public_ip" {
  value = azurerm_public_ip.controller.ip_address
}

output "controller_private_ip" {
  value = azurerm_network_interface.controller.private_ip_address
}

output "worker1_public_ip" {
  value = azurerm_public_ip.worker1.ip_address
}

output "worker1_private_ip" {
  value = azurerm_network_interface.worker1.private_ip_address
}