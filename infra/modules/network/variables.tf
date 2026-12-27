variable "env" {
  description = "Environment name, like dev or prod"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to build the network in"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "address_space" {
  description = "IP range for the whole VNet"
  type        = string
}

variable "subnet_prefixes" {
  description = "IP range for each subnet"
  type = object({
    web  = string
    db   = string
    data = string
  })
}

variable "tags" {
  type    = map(string)
  default = {}
}