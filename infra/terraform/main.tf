locals {
  prefix       = "${var.naming}-${var.environment}"
  cle_publique = trimspace(file(pathexpand(var.cle_publique)))
}

# Serveur Ubuntu vierge, accessible en SSH. Nginx sera installe par Ansible.
resource "docker_image" "noeud" {
  name         = "${var.naming}-noeud:1.0"
  keep_locally = true

  build {
    context = "${path.module}/noeud"
    build_args = {
      CLE_PUBLIQUE = local.cle_publique
    }
  }

  triggers = {
    dockerfile = filesha1("${path.module}/noeud/Dockerfile")
    cle        = sha1(local.cle_publique)
  }
}

module "web" {
  source   = "./modules/web"
  for_each = var.noeuds

  name      = "${local.prefix}-${each.key}"
  hostname  = each.key
  image_id  = docker_image.noeud.image_id
  ssh_port  = each.value.ssh
  host_port = each.value.http
}
