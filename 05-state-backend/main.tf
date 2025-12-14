terraform {
  required_version = ">= 1.5"
  
  backend "local" {
    path = "../shared-state/terraform.tfstate"
  }
}

provider "random" {}

resource "random_pet" "demo" {
  length    = 2
  separator = "-"
}
