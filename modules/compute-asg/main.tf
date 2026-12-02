# Dernière image Ubuntu 24.04, publiée par Canonical : la même base que le VPS, pour les mêmes rôles Ansible.
data "aws_ssm_parameter" "ami" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

locals {
  # Réglages des applications, rangés dans SSM Parameter Store sous ce chemin.
  parameter_path = "/${var.name}/"
}

# ---- Droits des serveurs ----

resource "aws_iam_role" "this" {
  name = var.name
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

# SSM : Ansible passe par là pour se connecter en SSH (aucun port ouvert sur internet). ECR : images Docker privées.
resource "aws_iam_role_policy_attachment" "managed" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
  ])
  role       = aws_iam_role.this.name
  policy_arn = each.value
}

# Lecture de ses propres réglages et des secrets donnés (mot de passe de la base).
resource "aws_iam_role_policy" "app" {
  role = aws_iam_role.this.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [{
        Effect   = "Allow"
        Action   = "ssm:GetParametersByPath"
        Resource = "arn:aws:ssm:*:*:parameter${trimsuffix(local.parameter_path, "/")}"
      }],
      length(var.secret_arns) == 0 ? [] : [{
        Effect   = "Allow"
        Action   = "secretsmanager:GetSecretValue"
        Resource = var.secret_arns
      }]
    )
  })
}

resource "aws_iam_instance_profile" "this" {
  name = var.name
  role = aws_iam_role.this.name
}

# ---- Modèle de serveur ----

# Ta clé publique : Ansible se connecte avec elle, d'abord en root (port 22), puis en admin (port 2222).
resource "aws_key_pair" "this" {
  key_name   = var.name
  public_key = var.ssh_public_key
}

resource "aws_launch_template" "this" {
  name_prefix            = "${var.name}-"
  image_id               = data.aws_ssm_parameter.ami.value
  instance_type          = var.instance_type
  key_name               = aws_key_pair.this.key_name
  vpc_security_group_ids = [var.security_group_id]

  iam_instance_profile {
    name = aws_iam_instance_profile.this.name
  }

  # Comme un VPS neuf : root accepte la clé, le temps qu'Ansible crée admin puis ferme root (rôle ssh).
  user_data = base64encode(<<-EOF
    #cloud-config
    disable_root: false
  EOF
  )

  # IMDSv2 obligatoire : protège les identifiants du serveur. 2 sauts : les conteneurs Docker y accèdent aussi.
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  block_device_mappings {
    device_name = "/dev/sda1"
    ebs {
      volume_size = 20
      volume_type = "gp3"
      encrypted   = true
    }
  }
}

# ---- Groupe de serveurs ----

resource "aws_autoscaling_group" "this" {
  name                = var.name
  vpc_zone_identifier = var.subnet_ids
  min_size            = var.min_size
  max_size            = var.max_size
  target_group_arns   = [var.target_group_arn]

  # EC2 et non ELB : un serveur neuf n'est pas encore configuré par Ansible, il ne doit pas être remplacé pour ça.
  # Le load balancer, lui, ne lui envoie du trafic qu'une fois que Traefik répond.
  health_check_type = "EC2"

  launch_template {
    id      = aws_launch_template.this.id
    version = aws_launch_template.this.latest_version
  }

  # Quand le modèle change, les serveurs sont remplacés un par un, sans coupure.
  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 90
    }
  }

  tag {
    key                 = "Name"
    value               = var.name
    propagate_at_launch = true
  }

  # L'inventaire dynamique d'ansible-infra trouve les serveurs grâce à cette étiquette.
  tag {
    key                 = "AnsibleGroup"
    value               = "web"
    propagate_at_launch = true
  }
}

# Ajoute ou retire des serveurs pour garder le processeur autour de 60 %.
resource "aws_autoscaling_policy" "cpu" {
  name                   = "cpu-60"
  autoscaling_group_name = aws_autoscaling_group.this.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 60
  }
}
