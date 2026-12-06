module "resource_groups" {
  source   = "./modules/resource_group"
  for_each = var.resource_groups

  name     = each.key
  location = coalesce(each.value.location, var.location)
  tags     = each.value.tags
}

module "storage_accounts" {
  source   = "./modules/storage_account"
  for_each = var.storage_accounts

  name                = each.key
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  location            = module.resource_groups[each.value.resource_group_key].location
  replication_type    = each.value.replication_type
  container_names     = each.value.container_names
  tags                = { Environment = "prod", ManagedBy = "Terraform" }
}
