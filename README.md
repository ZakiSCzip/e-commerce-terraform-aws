# E-commerce AWS com Terraform

Projeto desenvolvido para a atividade **Desenvolvimento de Projeto (AVANÇADO) – Unidade 6 | Capítulo 1**, do Capacita iRede.

O objetivo é provisionar uma infraestrutura de e-commerce na AWS utilizando **Terraform**, implementando uma API de produtos, uma API de pedidos e comunicação assíncrona através do Amazon SQS.

## Arquitetura

O projeto utiliza a seguinte arquitetura:

```text
Usuário
   |
   v
EC2 - API Flask
   |
   | POST /pedidos
   v
Amazon SQS
   |
   v
AWS Lambda
   |
   v
CloudWatch Logs
```

A infraestrutura é criada utilizando Terraform.

### Serviços utilizados

- Amazon VPC
- Subnet pública
- Internet Gateway
- Route Table
- Security Group
- Amazon EC2
- IAM
- Amazon SQS
- AWS Lambda
- Amazon CloudWatch

## Estrutura do projeto

```text
terraform/
├── lambda/
│   └── handler.py
├── ec2.tf
├── lambda.tf
├── outputs.tf
├── security.tf
├── sqs.tf
├── terraform.tf
├── variables.tf
├── vpc.tf
└── README.md
```

## Funcionamento

A instância EC2 executa uma aplicação desenvolvida em Python utilizando Flask.

A aplicação possui dois endpoints principais.

### Produtos

```http
GET /produtos
```

Retorna uma lista de produtos:

```json
[
  {
    "id": 1,
    "nome": "Teclado",
    "preco": 150
  },
  {
    "id": 2,
    "nome": "Mouse",
    "preco": 80
  }
]
```

### Pedidos

```http
POST /pedidos
```

Recebe um pedido em JSON e envia uma mensagem para a fila Amazon SQS `pedidos-a-processar`.

Exemplo:

```json
{
  "produto": "Teclado",
  "quantidade": 2
}
```

Depois que a mensagem chega ao SQS, a fila aciona automaticamente uma função AWS Lambda.

A Lambda processa a mensagem e registra o pedido no Amazon CloudWatch Logs.

## Como executar

É necessário possuir:

- Terraform instalado
- Conta AWS
- Credenciais AWS configuradas

Entre no diretório do Terraform:

```powershell
cd terraform
```

Inicialize o Terraform:

```powershell
terraform init
```

Formate os arquivos:

```powershell
terraform fmt
```

Valide a configuração:

```powershell
terraform validate
```

Confira as alterações:

```powershell
terraform plan
```

Crie a infraestrutura:

```powershell
terraform apply
```

Confirme digitando:

```text
yes
```

Ao terminar, o Terraform exibirá o endereço IP público da EC2.

Também é possível obtê-lo através de:

```powershell
terraform output -raw ip_publico_ec2
```

## Acessando a aplicação

No PowerShell:

```powershell
$ip = terraform output -raw ip_publico_ec2
```

Teste a API de produtos:

```powershell
Invoke-RestMethod "http://$ip/produtos"
```

Também é possível acessar pelo navegador:

```text
http://IP_PUBLICO/produtos
```

## Testando o fluxo de pedidos

No PowerShell:

```powershell
$ip = terraform output -raw ip_publico_ec2

Invoke-RestMethod `
  -Uri "http://$ip/pedidos" `
  -Method POST `
  -ContentType "application/json" `
  -Body '{"produto":"Teclado","quantidade":2}'
```

Resposta esperada:

```text
status
------
pedido recebido!
```

O fluxo executado será:

```text
POST /pedidos
      |
      v
EC2 / Flask
      |
      v
Amazon SQS
      |
      v
AWS Lambda
      |
      v
CloudWatch Logs
```

## Evidências

### Terraform

Infraestrutura provisionada através do Terraform.

![Terraform](docs/terraform.png)

---

### API de Produtos

Endpoint `/produtos` funcionando na instância EC2.

![API Produtos](docs/api-produtos.png)

---

### Teste da API de Pedidos

Requisição POST realizada para `/pedidos` e resposta `pedido recebido!`.

![API Pedidos](docs/api-pedidos.png)

---

### Amazon SQS

Fila criada:

```text
pedidos-a-processar
```

![Amazon SQS](docs/sqs.png)

---

### Trigger SQS → Lambda

A fila SQS está configurada como trigger da função Lambda e encontra-se com status `Enabled`.

![SQS Lambda Trigger](docs/sqs-trigger-lambda.png)

---

### AWS Lambda / CloudWatch

Após o envio do pedido, a Lambda é executada automaticamente.

O CloudWatch registra:

```text
Pedido recebido: {"produto": "Teclado", "quantidade": 2}
```

![CloudWatch](docs/cloud_watch.png)

## Resultado

A infraestrutura implementa com sucesso o fluxo:

```text
Usuário → EC2 (API) → SQS → Lambda → CloudWatch Logs
```

A API de produtos está disponível através da EC2 e a API de pedidos utiliza comunicação assíncrona através do Amazon SQS.

A Lambda é acionada automaticamente quando uma nova mensagem é enviada para a fila e registra o processamento no CloudWatch.

## Destruindo a infraestrutura

Após finalizar os testes e a avaliação, todos os recursos podem ser removidos através do Terraform:

```powershell
terraform destroy
```

Confirme digitando:

```text
yes
```

Isso remove os recursos provisionados pelo projeto e evita manter recursos AWS desnecessários.
