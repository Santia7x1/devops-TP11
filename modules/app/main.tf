terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

# ── Contenedor Postgres ───────────────────────────────────
resource "docker_container" "postgres" {
  name  = "${var.project_name}-postgres-${var.environment}"
  image = var.postgres_image

  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=${var.postgres_db}",
    "POSTGRES_PASSWORD=${var.postgres_password}",
    "POSTGRES_USER=postgres"
  ]

  ports {
    internal = 5432
    external = var.postgres_port
  }

  networks_advanced {
    name    = var.app_network_name
    aliases = ["postgres"]
  }

  volumes {
    volume_name    = var.postgres_volume_name
    container_path = "/var/lib/postgresql/data"
  }

  healthcheck {
    test         = ["CMD-SHELL", "pg_isready -U postgres"]
    interval     = "10s"
    timeout      = "5s"
    retries      = 5
    start_period = "10s"
  }

  labels {
    label = "project"
    value = var.project_name
  }
  labels {
    label = "environment"
    value = var.environment
  }
  labels {
    label = "managed-by"
    value = "terraform"
  }
}

# ── Contenedor Backend ────────────────────────────────────
resource "docker_container" "backend" {
  count = var.backend_replicas
  name  = "${var.project_name}-backend-${var.environment}-${count.index}"
  image = var.backend_image

  # Comando indispensable para que Python no muera al iniciar
 
  restart = "unless-stopped"

  depends_on = [docker_container.postgres]

  env = [
    "DB_HOST=postgres",
    "DB_PORT=5432",
    "DB_NAME=${var.postgres_db}",
    "DB_USER=postgres",
    "DB_PASSWORD=${var.postgres_password}",
    "APP_ENV=${var.environment}",
    "PORT=${var.backend_port}",
  ]

  dynamic "ports" {
    for_each = count.index == 0 ? [1] : []
    content {
      internal = var.backend_port
      external = var.backend_port
    }
  }

  networks_advanced {
    name    = var.app_network_name
    aliases = ["backend-${count.index}"]
  }

  healthcheck {
    test         = ["CMD-SHELL", "curl -f http://localhost:${var.backend_port}/health || exit 1"]
    interval     = "15s"
    timeout      = "5s"
    retries      = 3
    start_period = "30s"
  }

  labels {
    label = "project"
    value = var.project_name
  }
  labels {
    label = "environment"
    value = var.environment
  }
  labels {
    label = "managed-by"
    value = "terraform"
  }
  labels {
    label = "replica"
    value = tostring(count.index)
  }
}

# ── Contenedor Frontend ───────────────────────────────────
resource "docker_container" "frontend" {
  name  = "${var.project_name}-frontend-${var.environment}"
  image = var.frontend_image

  restart = "unless-stopped"

  depends_on = [docker_container.backend]

  ports {
    internal = 80
    external = var.frontend_port
  }

  networks_advanced {
    name    = var.app_network_name
    aliases = ["frontend"]
  }

  healthcheck {
    test         = ["CMD-SHELL", "wget -q --spider http://localhost/ || exit 1"]
    interval     = "15s"
    timeout      = "5s"
    retries      = 3
    start_period = "10s"
  }

  labels {
    label = "project"
    value = var.project_name
  }
  labels {
    label = "environment"
    value = var.environment
  }
  labels {
    label = "managed-by"
    value = "terraform"
  }
}
