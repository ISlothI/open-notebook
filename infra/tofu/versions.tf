terraform {
  required_version = ">= 1.13.0"

  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "3.6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }
  }

  # One person, one disposable local cluster: the state stays next to it and is never committed.
  backend "local" {
    path = "../../.local/tofu/terraform.tfstate"
  }
}

provider "kubernetes" {
  config_path = var.kubeconfig
}
