output "public_ip" { value = azurerm_public_ip.pip.ip_address }
output "ssh" {
  value = "ssh -o StrictHostKeyChecking=no -i ./id_ed25519 ${var.admin_username}@${azurerm_public_ip.pip.ip_address}"
}

# Optional: verify Vault reads (sensitive; still stored in state!)
output "owui_email" {
  value     = local.owui_email
  sensitive = true
}
output "owui_pass" {
  value     = local.owui_pass
  sensitive = true
}
