# terraform-aws-novasphere-web

Module Terraform pour la partie web du projet NovaSphere. Il crée les Security Groups, le
Launch Template, l'ALB avec son target group et son listener, et l'ASG. Le VPC n'est pas créé
ici : il vient de l'appelant (module public terraform-aws-modules/vpc dans notre projet).
Le module n'a pas de bloc provider, c'est l'appelant qui le configure.

## Exemple d'appel

```hcl
module "web" {
  source = "git::https://github.com/assil95-dev/terraform-aws-novasphere-web.git?ref=v1.0.1"

  project               = "novasphere"
  environment           = "dev"
  region                = "us-east-1"
  vpc_id                = module.vpc.vpc_id
  subnet_ids            = module.vpc.public_subnets
  ami_id                = data.aws_ami.al2023.id
  instance_type         = "t3.micro"
  instance_profile_name = "LabInstanceProfile"
  min_size              = 2
  max_size              = 4
}
```

## Entrées principales

environment doit valoir dev ou prod, et min_size doit être au moins 2 : les autres valeurs
sont refusées par une validation. Le script de démarrage reçoit seulement le projet,
l'environnement et la région, jamais le secret : il le lit lui-même dans Parameter Store au
chemin /<project>/<environment>/app_secret. Ce paramètre n'est pas créé ici, c'est le projet
qui appelle le module qui s'en charge.

## Sorties

alb_dns_name (adresse de l'ALB), target_group_arn et asg_name.

## Tests

Les tests sont dans tests/main.tftest.hcl et utilisent un provider simulé (mock_provider),
donc ils ne demandent aucun identifiant AWS et ne créent rien :

```bash
terraform init
terraform test
```

Ils tournent aussi dans la CI du module à chaque push et pull request.

## Versions

On ne déplace jamais un tag publié. Pour toute modification : branche, pull request, merge,
puis nouveau tag (v1.0.0, puis v1.0.1 pour la correction de la description du SG).
