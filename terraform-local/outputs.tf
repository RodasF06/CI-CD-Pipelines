output "private_ip" {
  value       = try(aws_instance.web_app[0].private_ip, null)
  description = "IP privada de la instancia dentro de la subred aislada"
}

output "ecr_repository_url" {
  value       = aws_ecr_repository.app_repo.repository_url
  description = "URL del repositorio ECR de la aplicacion"
}
