
variable "region" {
  description = "Region en donde se realizara el despliegue"
  type        = string
  default     = "us-east-1"
}

variable "cidr_block" {
  description = "Cidr para la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_cidr_block" {
  description = "Cidr para la subnet publica"
  type        = string
}

variable "deploy_ec2" {
  description = "Controla si se debe desplegar la instancia EC2"
  type        = bool
  default     = false
}

variable "ami_id" {
  description = "ID de la Golden AMI construida por Packer"
  type        = string
  default     = null
  nullable    = true
}
