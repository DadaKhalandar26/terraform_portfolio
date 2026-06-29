# Windows 
data "azurerm_subnet" "terrafomr_vnet_subnet1" {
  name                 = "terraform-subnet1"
  virtual_network_name = azurerm_virtual_network.terrafomr_vnet.name
  resource_group_name  = azurerm_resource_group.RG1.name
}


resource "azurerm_network_interface" "vm1_nic-1" {
  name                = "vm1-nic-1"
  location            = azurerm_virtual_network.terrafomr_vnet.location
  resource_group_name = azurerm_resource_group.RG1.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.terrafomr_vnet_subnet1.id
    private_ip_address_allocation = var.ip_address_allocation[0]
    public_ip_address_id          = azurerm_public_ip.vm1_public_ip.id
  }
}

resource "azurerm_windows_virtual_machine" "VM1" {
  name                = "VM1"
  resource_group_name = azurerm_resource_group.RG1.name
  location            = azurerm_virtual_network.terrafomr_vnet.location
  size                = var.vm_sizes["large"]
  admin_username      = var.vm_admin_username
  admin_password      = var.vm_admin_password
  network_interface_ids = [
    azurerm_network_interface.vm1_nic-1.id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = var.images["windows_2022"].publisher
    offer     = var.images["windows_2022"].offer
    sku       = var.images["windows_2022"].sku
    version   = var.images["windows_2022"].version
  }
}


data "azurerm_subnet" "test_subnet1" {
  name                 = "test-subnet1"
  virtual_network_name = azurerm_virtual_network.test_vnet.name
  resource_group_name  = azurerm_resource_group.RG1.name
}


resource "azurerm_network_interface" "vm2_nic-1" {
  name                = "vm2-nic-1"
  location            = azurerm_virtual_network.test_vnet.location
  resource_group_name = azurerm_resource_group.RG1.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.test_subnet1.id
    private_ip_address_allocation = var.ip_address_allocation[0]
  }
}

resource "azurerm_linux_virtual_machine" "VM2" {
  name                            = "VM2"
  resource_group_name             = azurerm_resource_group.RG1.name
  location                        = azurerm_virtual_network.test_vnet.location
  size                            = var.vm_sizes["large"]
  admin_username                  = var.vm_admin_username
  admin_password                  = var.vm_admin_password
  disable_password_authentication = false
  network_interface_ids = [
    azurerm_network_interface.vm2_nic-1.id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  boot_diagnostics {
    storage_account_uri = azurerm_storage_account.vms_boot_diagnostics_storage.primary_blob_endpoint
  }

  source_image_reference {
    publisher = var.images["ubuntu_2404"].publisher
    offer     = var.images["ubuntu_2404"].offer
    sku       = var.images["ubuntu_2404"].sku
    version   = var.images["ubuntu_2404"].version
  }
}