resource "docker_container" "web" {
  name     = var.name
  hostname = var.hostname
  image    = var.image_id

  # 127.0.0.1 : accessible seulement depuis ce poste
  ports {
    internal = 22
    external = var.ssh_port
    ip       = "127.0.0.1"
  }

  ports {
    internal = 80
    external = var.host_port
    ip       = "127.0.0.1"
  }
}
