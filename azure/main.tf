import {
  to = azurerm_resource_group.RG1
  id = "/subscriptions/${var.subscription_id}/resourceGroups/RG1"
}

resource "azurerm_resource_group" "RG1" {
  name     = "RG1"
  location = "West US"
}