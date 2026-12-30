locals {
  prefix = "tf-${var.environment}"
}

# --- Networks ---
resource "docker_network" "frontend" {
  name = "${local.prefix}-frontend"
}

resource "docker_network" "backend" {
  name     = "${local.prefix}-backend"
  internal = true
}

# --- Volume ---
resource "docker_volume" "db_data" {
  name = "${local.prefix}-db-data"
}

# --- Images ---
resource "docker_image" "web" {
  name         = "nginx:1.30-alpine"
  keep_locally = true
}

resource "docker_image" "api" {
  name         = var.api_image
  keep_locally = true
}

resource "docker_image" "db" {
  name         = "postgres:17-alpine"
  keep_locally = true
}

# --- Database ---
resource "docker_container" "db" {
  name         = "${local.prefix}-db"
  image        = docker_image.db.image_id
  restart      = "unless-stopped"
  network_mode = "bridge"
  wait         = true
  wait_timeout = 90

  env = [
    "POSTGRES_USER=app",
    "POSTGRES_DB=app",
    "POSTGRES_PASSWORD=${var.db_password}",
  ]

  volumes {
    volume_name    = docker_volume.db_data.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name    = docker_network.backend.name
    aliases = ["db"]
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -h 127.0.0.1 -U app -d app"]
    interval = "10s"
    timeout  = "5s"
    retries  = 5
  }
}

# --- API ---
resource "docker_container" "api" {
  name         = "${local.prefix}-api"
  image        = docker_image.api.image_id
  restart      = "unless-stopped"
  network_mode = "bridge"

  env = [
    "DB_HOST=db",
    "DB_NAME=app",
    "DB_USER=app",
    "DB_PASSWORD=${var.db_password}",
  ]

  networks_advanced {
    name    = docker_network.frontend.name
    aliases = ["api"]
  }

  networks_advanced {
    name = docker_network.backend.name
  }

  depends_on = [docker_container.db]
}

# --- Web ---
resource "docker_container" "web" {
  name         = "${local.prefix}-web"
  image        = docker_image.web.image_id
  restart      = "unless-stopped"
  network_mode = "bridge"

  ports {
    internal = 80
    external = var.web_port
  }

  networks_advanced {
    name = docker_network.frontend.name
  }

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = <<-EOT
      server {
        listen 80;

        location / {
          root  /usr/share/nginx/html;
          index index.html;
        }

        location /api/ {
          proxy_pass http://api:80/;
          proxy_set_header Host $host;
        }
      }
    EOT
  }

  depends_on = [docker_container.api]
}
# --- Imported: created manually with docker CLI ---
resource "docker_volume" "manual" {
  name = "tf-manual-volume"
}
