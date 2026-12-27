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

variable "deploy_data" {
  type    = bool
  default = false
}

variable "suffix" {
  type    = string
  default = ""
}

variable "databricks_app_object_id" {
  type    = string
  default = ""
}

variable "alert_email" {
  type    = string
  default = ""
}