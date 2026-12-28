variable "environment" {
  type    = string
  default = "dev"
}

variable "naming" {
  type    = string
  default = "smartcampus"
}

variable "docker_host" {
  type        = string
  description = "Adresse du moteur Docker. Valeur par defaut : Linux ou WSL."
  default     = "unix:///var/run/docker.sock"
}

variable "cle_publique" {
  type        = string
  description = "Chemin de la cle publique SSH utilisee par Ansible"
  default     = "~/.ssh/smartcampus_tp.pub"
}

variable "noeuds" {
  type = map(object({
    ssh  = number
    http = number
  }))
  description = "Serveurs a creer, avec leurs ports sur le poste"
  default = {
    web1 = { ssh = 2221, http = 8081 }
    web2 = { ssh = 2222, http = 8082 }
  }
}
