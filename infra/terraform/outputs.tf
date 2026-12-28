output "conteneurs" {
  value = { for nom, noeud in module.web : nom => noeud.container_name }
}

# Lien avec Ansible :
#   terraform output -raw inventaire > ../ansible/inventaire/hosts.ini
output "inventaire" {
  value = templatefile("${path.module}/hosts.tftpl", {
    noeuds = var.noeuds
  })
}
