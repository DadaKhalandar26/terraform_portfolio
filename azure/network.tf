#East US terraform security group
resource "azurerm_network_security_group" "terrafomr_vnet_security_group" {
  name                = "terraform-security-group"
  location            = azurerm_virtual_network.terrafomr_vnet.location
  resource_group_name = azurerm_resource_group.RG1.name
  # RDP to VM1 only from the operator's trusted range (no "any" source)
  security_rule {
    name                       = "allow-rdp-from-admin"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefixes    = var.admin_source_cidrs
    destination_address_prefix = "*"
  }
  # Traffic between the peered VNets is allowed by Azure's default AllowVnetInBound rule;
  # everything else from the Internet hits the default DenyAllInBound rule.
}

#West US terraform security group
resource "azurerm_network_security_group" "test_vnet_security_group" {
  name                = "test-security-group"
  location            = "West US"
  resource_group_name = azurerm_resource_group.RG1.name
  # VM2 has no public IP: SSH is reachable only from inside the peered VNets
  security_rule {
    name                       = "allow-ssh-from-vnet"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }
}

# East US terraform Vnet
resource "azurerm_virtual_network" "terrafomr_vnet" {
  name                = "terraform_vnet"
  location            = "East US"
  resource_group_name = azurerm_resource_group.RG1.name
  address_space       = ["10.0.0.0/16"]
  dns_servers         = ["10.0.0.4", "10.0.0.5"]
  tags                = { environment = "dev" }
}

resource "azurerm_subnet" "terraform_subnet1" {
  name                 = "terraform-subnet1"
  resource_group_name  = azurerm_resource_group.RG1.name
  virtual_network_name = azurerm_virtual_network.terrafomr_vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_subnet_network_security_group_association" "terraform_subnet1_nsg_link" {
  subnet_id                 = azurerm_subnet.terraform_subnet1.id
  network_security_group_id = azurerm_network_security_group.terrafomr_vnet_security_group.id
}

# West US test Vnet
resource "azurerm_virtual_network" "test_vnet" {
  name                = "test_vnet"
  location            = "West US"
  resource_group_name = azurerm_resource_group.RG1.name
  address_space       = ["10.1.0.0/16"]
  dns_servers         = ["10.1.0.4", "10.1.0.5"]
  tags                = { environment = "dev" }
}

resource "azurerm_subnet" "test-subnet1" {
  name                 = "test-subnet1"
  resource_group_name  = azurerm_resource_group.RG1.name
  virtual_network_name = azurerm_virtual_network.test_vnet.name
  address_prefixes     = ["10.1.1.0/24"]
}

resource "azurerm_subnet_network_security_group_association" "test_subnet1_nsg_link" {
  subnet_id                 = azurerm_subnet.test-subnet1.id
  network_security_group_id = azurerm_network_security_group.test_vnet_security_group.id
}

# Vnet peeting between terraform_vnet --> test_vnet
resource "azurerm_virtual_network_peering" "terraform_vnet-to-test_vnet" {
  name                      = "terraform_vnet-to-test_vnet"
  resource_group_name       = azurerm_resource_group.RG1.name
  virtual_network_name      = azurerm_virtual_network.terrafomr_vnet.name
  remote_virtual_network_id = azurerm_virtual_network.test_vnet.id
}

# Vnet peeting between test_vnet --> terraform_vnet
resource "azurerm_virtual_network_peering" "test_vnet-to-terraform_vnet" {
  name                      = "test_vnet-to-terraform_vnet"
  resource_group_name       = azurerm_resource_group.RG1.name
  virtual_network_name      = azurerm_virtual_network.test_vnet.name
  remote_virtual_network_id = azurerm_virtual_network.terrafomr_vnet.id
}

resource "azurerm_public_ip" "vm1_public_ip" {
  name                = "vm1publicip"
  resource_group_name = azurerm_resource_group.RG1.name
  location            = azurerm_virtual_network.terrafomr_vnet.location
  allocation_method   = "Static"

  tags = {
    environment = "development"
  }
}