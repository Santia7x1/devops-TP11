# ============================================
# main.tf — Orquestación de módulos y proveedores
# TP 11 — Plan DevOps
# ============================================

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }

  backend "local" {
    path = "terraform.tfstate"
  }
}

# ── Módulo de redes ───────────────────────────────────────
module "network" {
  source = "./modules/network"

  project_name      = var.project_name
  environment       = var.environment
  app_subnet        = var.network_subnet
  monitoring_subnet = var.monitoring_subnet
}

# ── Módulo de almacenamiento ──────────────────────────────
module "storage" {
  source = "./modules/storage"

  project_name = var.project_name
  environment  = var.environment
}

# ── Módulo de la app ──────────────────────────────────────
module "app" {
  source            = "./modules/app"
  project_name      = var.project_name
  environment       = var.environment
  postgres_image    = var.postgres_image
  backend_image     = var.backend_image
  frontend_image    = var.frontend_image
  postgres_db       = var.postgres_db
  postgres_password = var.postgres_password
  postgres_port     = var.postgres_port
  backend_port      = var.backend_port
  backend_replicas  = var.backend_replicas
  frontend_port     = var.frontend_port

  app_network_name     = module.network.app_network_name
  postgres_volume_name = module.storage.postgres_volume_name
}
