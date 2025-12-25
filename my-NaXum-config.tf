terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.0.1"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

# Requirement: A Docker network for container communication
resource "docker_network" "gracy_net" {
  name = "gracy-NaXum-network"
}

# Requirement: MariaDB container with persistent storage
resource "docker_container" "gracy_db" {
  name  = "gracy-database-container"
  image = "mariadb:latest"
  networks_advanced { name = docker_network.gracy_net.name }
  env   = [
    "MYSQL_ROOT_PASSWORD=pass1234",
    "MYSQL_DATABASE=wordpress"
  ]
  volumes {
    host_path      = "/home/gnaxum/my_db_data"
    container_path = "/var/lib/mysql"
  }
}

# Requirement: WordPress container with bind-mounted volumes
resource "docker_container" "gracy_web" {
  name  = "gracy-web-container"
  image = "wordpress:6.7.1-php8.3-apache"
  networks_advanced { name = docker_network.gracy_net.name }
  ports {
    internal = 80
    external = 80
  }
  env = [
    "WORDPRESS_DB_HOST=gracy-database-container",
    "WORDPRESS_DB_USER=root",
    "WORDPRESS_DB_PASSWORD=pass1234",
    "WORDPRESS_DB_NAME=wordpress"
  ]
  volumes {
    host_path      = "/home/gnaxum/gracious_web_files"
    container_path = "/var/www/html"
  }
}
