variable "rg_name" {
  description = "Name of the Azure Resource Group"
  type        = string
  default     = "rg-antigravity-step2-dev"
}

variable "location" {
  description = "Azure region where the Resource Group will be created"
  type        = string
  default     = "East US"
}
