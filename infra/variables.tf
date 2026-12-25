variable "env" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "address_space" {
  type = string
}

variable "subnet_prefixes" {
  type = object({
    web  = string
    db   = string
    data = string
  })
}