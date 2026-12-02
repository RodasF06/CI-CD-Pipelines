resource "aws_ecr_repository" "app_repo" {
  name                 = "mi-app-repo"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Environment = "Dev"
    Project     = "CI-CD-Pipeline"
  }
}

resource "aws_instance" "web_app" {
  count = var.deploy_ec2 ? 1 : 0

  ami                    = var.ami_id
  instance_type          = "t2.micro"
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name
  subnet_id              = aws_subnet.private.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  lifecycle {
    precondition {
      condition     = var.ami_id != null && can(regex("^ami-[0-9a-f]+$", var.ami_id))
      error_message = "Cuando deploy_ec2=true, ami_id debe contener un ID de AMI válido generado por Packer."
    }
  }

  depends_on = [
    aws_ecr_repository.app_repo,
    aws_cloudwatch_log_group.app_logs,
    aws_ssm_parameter.app_env,
    aws_iam_role_policy_attachment.ecr_read,
    aws_iam_role_policy_attachment.ssm_managed,
    aws_iam_role_policy_attachment.ssm_params_attach,
    aws_iam_role_policy_attachment.cloudwatch_logs_attach,
    aws_vpc_endpoint.s3,
    aws_vpc_endpoint.ecr_api,
    aws_vpc_endpoint.ecr_dkr,
    aws_vpc_endpoint.ssm,
    aws_vpc_endpoint.ssm_messages,
    aws_vpc_endpoint.ec2_messages,
    aws_vpc_endpoint.logs,
    aws_vpc_endpoint.sts
  ]

  user_data = <<-EOF
  #!/bin/bash
  set -euo pipefail

  # Iniciar Docker (ya instalado por Packer)
  systemctl start docker

  REGION="${var.region}"
  ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
  REPO_URL="$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com"
  LOG_GROUP_NAME="/aws/ec2/cicd-project-app"

  # Obtener configuracion desde SSM
  APP_ENV=$(aws ssm get-parameter \
    --name "/cicd-project/dev/APP_ENV" \
    --region "$REGION" \
    --query "Parameter.Value" \
    --output text)

  # Autenticarse en ECR con reintentos
  LOGIN_SUCCESS=false

  for i in {1..5}; do
    if aws ecr get-login-password --region "$REGION" | \
      docker login --username AWS --password-stdin "$REPO_URL"; then
      LOGIN_SUCCESS=true
      break
    fi
    sleep 10
  done

  if [ "$LOGIN_SUCCESS" != "true" ]; then
    echo "No se pudo autenticar en ECR"
    exit 1
  fi

  # Descargar la imagen
  docker pull "$REPO_URL/mi-app-repo:latest"

  # Ejecutar la aplicacion
  docker run -d -p 80:80 \
    -e APP_ENV="$APP_ENV" \
    --name web-app-container \
    --log-driver=awslogs \
    --log-opt awslogs-region="$REGION" \
    --log-opt awslogs-group="$LOG_GROUP_NAME" \
    --log-opt awslogs-stream="web-container-instance" \
    "$REPO_URL/mi-app-repo:latest"

  EOF

  tags = {
    Name = "WebServer-Docker-Private"
  }
}
