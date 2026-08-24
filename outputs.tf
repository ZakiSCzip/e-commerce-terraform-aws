# Depois do apply, mostra essas informações na tela
output "ip_publico_ec2" {
  description = "IP público da instância EC2"
  value       = aws_instance.api.public_ip
}
