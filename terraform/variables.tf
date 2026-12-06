variable "location" {
  type        = string
  description = "Default Azure region."
  default     = "centralindia"
}

variable "resource_groups" {
  type = map(object({
    location = optional(string)
    tags     = optional(map(string), {})
  }))
  description = "Map of Resource Groups."
  default = {
    "rg-provider-ver-prod" = {
      location = "centralindia"
      tags     = { Environment = "prod", ManagedBy = "Terraform" }
    }
  }
}

variable "storage_accounts" {
  type = map(object({
    resource_group_key = string
    replication_type   = optional(string, "LRS")
    container_names    = optional(list(string), ["artifacts"])
  }))
  description = "Map of Storage Accounts managed via child module."
  default = {
    "stproviderver001" = {
      resource_group_key = "rg-provider-ver-prod"
    }
  }
}
