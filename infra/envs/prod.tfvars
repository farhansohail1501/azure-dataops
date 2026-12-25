env                 = "prod"
resource_group_name = "rg-dataops-prod"
address_space       = "10.1.0.0/16"
subnet_prefixes = {
  web  = "10.1.1.0/24"
  db   = "10.1.2.0/24"
  data = "10.1.3.0/24"
}