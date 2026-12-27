variable "env" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "suffix" {
  description = "A few letters to make names unique in Azure"
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}