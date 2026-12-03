variable "region" {
  description = "Region de AWS donde se desplegara la infraestructura de Packer"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr_block" {
  description = "Bloque CIDR de la VPC dedicada a Packer"
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidr_block" {
  description = "Bloque CIDR de la subnet publica para la instancia temporal"
  type        = string
  default     = "10.20.1.0/24"
}

variable "availability_zone" {
  description = "Zona de disponibilidad donde se desplegara la subnet"
  type        = string
  default     = "us-east-1a"
}

variable "project_name" {
  description = "Nombre identificador del proyecto"
  type        = string
  default     = "CI-CD-Pipeline"
}

variable "environment" {
  description = "Entorno de despliegue"
  type        = string
  default     = "Dev"
}
