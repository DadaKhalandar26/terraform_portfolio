output "VM1_IP_Address" {
  description = "Retrviewing VM1 IP"
  value       = azurerm_windows_virtual_machine.VM1.private_ip_address
}


output "VM2_IP_Address" {
  description = "Retrviewing VM1 IP"
  value       = azurerm_linux_virtual_machine.VM2.private_ip_address
}