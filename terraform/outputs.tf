output "resource_group_ids" {
  description = "Map of Resource Group IDs."
  value       = { for k, m in module.resource_groups : k => m.id }
}

output "storage_account_ids" {
  description = "Map of Storage Account IDs."
  value       = { for k, m in module.storage_accounts : k => m.id }
}
