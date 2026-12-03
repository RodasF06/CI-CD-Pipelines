output "packer_vpc_id" {
  description = "ID de la VPC dedicada a Packer"
  value       = aws_vpc.packer_vpc.id
}

output "packer_public_subnet_id" {
  description = "ID de la subnet publica para construir la Golden AMI"
  value       = aws_subnet.packer_public_subnet.id
}

output "packer_public_subnet_cidr" {
  description = "Bloque CIDR de la subnet publica"
  value       = aws_subnet.packer_public_subnet.cidr_block
}