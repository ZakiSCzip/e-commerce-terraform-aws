#Configuração do EC2

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }
}

#A instância EC2 que rodará as duas api

resource "aws_instance" "api" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.publica.id

  vpc_security_group_ids = [
    aws_security_group.sg_api.id
  ]
  user_data_replace_on_change = true

  user_data = <<-EOF
#!/bin/bash
set -eux

apt-get update -y
apt-get install -y python3-pip

pip3 install flask boto3

mkdir -p /opt/api

cat > /opt/api/app.py <<'PYEOF'
from flask import Flask, jsonify, request
import boto3
import json
import os

app = Flask(__name__)

sqs = boto3.client("sqs")
FILA_URL = os.environ["FILA_URL"]

@app.route("/produtos")
def produtos():
    return jsonify([
        {"id": 1, "nome": "Teclado", "preco": 150},
        {"id": 2, "nome": "Mouse", "preco": 80}
    ])

@app.route("/pedidos", methods=["POST"])
def criar_pedido():
    pedido = request.get_json()

    sqs.send_message(
        QueueUrl=FILA_URL,
        MessageBody=json.dumps(pedido)
    )

    return jsonify({"status": "pedido recebido!"}), 201
PYEOF

cat > /etc/systemd/system/api.service <<'SERVICEEOF'
[Unit]
Description=API Flask E-commerce
After=network.target

[Service]
WorkingDirectory=/opt/api
Environment="FILA_URL=${aws_sqs_queue.pedidos.url}"
Environment="AWS_DEFAULT_REGION=${var.regiao}"
ExecStart=/usr/bin/python3 -m flask --app app run --host=0.0.0.0 --port=80
Restart=always

[Install]
WantedBy=multi-user.target
SERVICEEOF

systemctl daemon-reload
systemctl enable api
systemctl start api
EOF

  iam_instance_profile = aws_iam_instance_profile.ec2_perfil.name

  tags = {
    Name = "${var.E_commerce}-ec2"
  }
}

# Permissão que a EC2 precisa: enviar mensagens pra fila
resource "aws_iam_role" "ec2_role" {
  name = "${var.E_commerce}-ec2-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" } # quem pode assumir: EC2s
    }]
  })
}

# Anexa a política de enviar mensagem pro SQS
resource "aws_iam_role_policy" "enviar_sqs" {
  name = "enviar-sqs"
  role = aws_iam_role.ec2_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["sqs:SendMessage"]       # só isso: mandar msg
      Resource = aws_sqs_queue.pedidos.arn # só nessa fila
    }]
  })
}

resource "aws_iam_instance_profile" "ec2_perfil" {
  name = "${var.E_commerce}-perfil"
  role = aws_iam_role.ec2_role.name
}