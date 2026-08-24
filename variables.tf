variable "E_commerce" {
  description = "O projeto que irei trabalhar"
  type        = string
  default     = "e_commerce"
}

variable "regiao" {
  description = "A região da AWS onde os recursos serão provisionados"
  type        = string
  default     = "us-east-2"

}

variable "cidr_vpc" {
  description = "A faixa de endereços CIDR para a VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "cidr_subnet" {
  description = "A faixa de endereços CIDR para a Subnet"
  type        = string
  default     = "10.0.1.0/24"
}