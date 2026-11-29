variable "project" {
  description = "Nom du projet, utilisé dans les noms de ressources et le chemin Parameter Store."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,19}$", var.project))
    error_message = "project : 2 à 20 caractères, minuscules, chiffres et tirets, commence par une lettre."
  }
}

variable "environment" {
  description = "Environnement : dev ou prod."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment doit valoir \"dev\" ou \"prod\"."
  }
}

variable "region" {
  description = "Région AWS (sert au script de démarrage pour lire Parameter Store)."
  type        = string
  default     = "us-east-1"
}

variable "vpc_id" {
  description = "ID du VPC (fourni par le module public du registre, appelé dans l'environnement)."
  type        = string
}

variable "subnet_ids" {
  description = "Subnets publics, un par zone de disponibilité (au moins 2)."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "Il faut au moins 2 subnets (2 zones de disponibilité)."
  }
}

variable "ami_id" {
  description = "AMI des instances."
  type        = string
}

variable "instance_type" {
  description = "Type d'instance EC2."
  type        = string
  default     = "t3.micro"
}

variable "instance_profile_name" {
  description = "Nom du profil IAM des instances (LabInstanceProfile dans le Learner Lab)."
  type        = string
}

variable "min_size" {
  description = "Nombre minimum d'instances (exigence du projet : au moins 2)."
  type        = number
  default     = 2

  validation {
    condition     = var.min_size >= 2
    error_message = "min_size doit être >= 2 (haute disponibilité sur 2 zones)."
  }
}

variable "max_size" {
  description = "Nombre maximum d'instances."
  type        = number
  default     = 4

  validation {
    condition     = var.max_size >= var.min_size
    error_message = "max_size doit être >= min_size."
  }
}

variable "tags" {
  description = "Tags supplémentaires."
  type        = map(string)
  default     = {}
}
