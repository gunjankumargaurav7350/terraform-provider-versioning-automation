variable "location" {
  type        = string
  description = "Azure region for resources."
  default     = "centralindia"
}

variable "environment" {
  type        = string
  description = "Target environment name."
  default     = "prod"
}
