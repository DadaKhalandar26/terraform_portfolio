resource "azurerm_storage_account" "vms_boot_diagnostics_storage" {
  name                     = "storage-${var.subscription_id}"
  resource_group_name      = azurerm_resource_group.RG1.name
  location                 = azurerm_resource_group.RG1.location
  account_tier             = "Standard"
  account_replication_type = "GRS"

  tags = {
    environment = "development"
  }
}