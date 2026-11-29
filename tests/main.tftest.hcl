# provider simulé, pas besoin d'identifiants aws
mock_provider "aws" {}

variables {
  project               = "demo"
  environment           = "dev"
  vpc_id                = "vpc-0123456789abcdef0"
  subnet_ids            = ["subnet-aaaa1111", "subnet-bbbb2222"]
  ami_id                = "ami-0123456789abcdef0"
  instance_profile_name = "LabInstanceProfile"
}

run "securite_instances" {
  command = plan

  assert {
    condition     = aws_launch_template.web.metadata_options[0].http_tokens == "required"
    error_message = "IMDSv2 doit être exigé."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.web_from_alb.from_port == 80
    error_message = "Les instances ne doivent accepter que le port 80 (depuis l'ALB)."
  }
}

run "autoscaling" {
  command = plan

  assert {
    condition     = aws_autoscaling_group.web.health_check_type == "ELB"
    error_message = "health_check_type doit être ELB."
  }

  assert {
    condition     = aws_autoscaling_group.web.min_size >= 2
    error_message = "L'ASG doit avoir au moins 2 instances."
  }
}

run "environnement_invalide_refuse" {
  command = plan

  variables {
    environment = "staging"
  }

  expect_failures = [var.environment]
}

run "min_size_trop_petit_refuse" {
  command = plan

  variables {
    min_size = 1
  }

  expect_failures = [var.min_size]
}
