resource "aws_sqs_queue" "pedidos" {
  name                       = "pedidos-a-processar"
  visibility_timeout_seconds = 60
  tags = {

    Name = "pedidos-a-processar"
  }
}