env                 = "dev"
resource_group_name = "rg-dataops-dev"
address_space       = "10.0.0.0/16"

subnet_prefixes = {
  web  = "10.0.1.0/24"
  db   = "10.0.2.0/24"
  data = "10.0.3.0/24"
}

deploy_data = true
suffix      = "fs01"