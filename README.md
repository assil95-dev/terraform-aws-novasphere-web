# terraform-aws-novasphere-web

Module Terraform pour la partie web du projet NovaSphere. Il crée les Security Groups,
le Launch Template, l'ALB avec son target group et son listener, et l'ASG.

## Exemple d'appel

```hcl
module "web" {
  source = "git::https://github.com/<ORG>/terraform-aws-novasphere-web.git?ref=v1.0.0"

  project               = "novasphere"
  environment           = "dev"
  vpc_id                = module.vpc.vpc_id
  subnet_ids            = module.vpc.public_subnets
  ami_id                = data.aws_ami.al2023.id
  instance_profile_name = "LabInstanceProfile"
}
```

Le script bootstrap.sh va lire le paramètre `/<project>/<environment>/app_secret` dans
Parameter Store. Ce paramètre n'est pas créé ici, c'est le projet qui appelle le module
qui s'en charge.

## Tests

`terraform test` suffit, le provider est simulé donc pas besoin d'identifiants AWS.

## Versions

On pose un tag à chaque évolution (v1.0.0, v1.1.0...) et on ne modifie jamais un tag déjà publié.
