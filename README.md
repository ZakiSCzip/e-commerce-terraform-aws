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

Toda a infraestrutura é provisionada utilizando Terraform.

### Serviços utilizados

- Amazon VPC
- Subnet pública
- Internet Gateway
- Route Table
- Security Group
- Amazon EC2
- AWS IAM
- Amazon SQS
- AWS Lambda
- Amazon CloudWatch

## Estrutura do projeto

```text
e-commerce-terraform-aws/
├── docs/
│   ├── api-pedidos.png
│   ├── api-produtos.png
│   ├── cloud_watch.png
│   ├── sqs-trigger-lambda.png
│   ├── sqs.png
│   └── terraform.png
│
├── lambda/
│   └── handler.py
│
├── .gitignore
├── .terraform.lock.hcl
├── README.md
├── ec2.tf
├── lambda.tf
├── outputs.tf
├── security.tf
├── sqs.tf
├── terraform.tf
├── variables.tf
└── vpc.tf
```

## Funcionamento

A instância EC2 executa uma aplicação desenvolvida em Python utilizando Flask.

A aplicação possui dois endpoints principais:

- `GET /produtos`
- `POST /pedidos`

### API de Produtos

O endpoint:

```http
GET /produtos
```

retorna uma lista de produtos disponíveis.

Exemplo de resposta:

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

### API de Pedidos

O endpoint:

```http
POST /pedidos
```

recebe um pedido em formato JSON.

Exemplo:

```json
{
  "produto": "Teclado",
  "quantidade": 2
}
```

A API envia o pedido para a fila Amazon SQS:

```text
pedidos-a-processar
```

Quando uma mensagem chega à fila, o Amazon SQS aciona automaticamente a função AWS Lambda.

A Lambda processa a mensagem e registra o pedido no Amazon CloudWatch Logs.

O fluxo completo é:

```text
Usuário
   |
   | POST /pedidos
   v
EC2 / Flask
   |
   | SendMessage
   v
Amazon SQS
   |
   | Trigger
   v
AWS Lambda
   |
   v
CloudWatch Logs
```

## Como executar

### Pré-requisitos

É necessário possuir:

- Git
- Terraform instalado
- AWS CLI configurada
- Conta AWS
- Credenciais AWS válidas

### 1. Clonar o repositório

```powershell
git clone https://github.com/ZakiSCzip/e-commerce-terraform-aws.git
```

### 2. Entrar na pasta do projeto

```powershell
cd e-commerce-terraform-aws
```

### 3. Inicializar o Terraform

```powershell
terraform init
```

Esse comando inicializa o diretório e baixa os providers necessários.

### 4. Formatar os arquivos

```powershell
terraform fmt
```

### 5. Validar a configuração

```powershell
terraform validate
```

Resultado esperado:

```text
Success! The configuration is valid.
```

### 6. Visualizar o plano

```powershell
terraform plan
```

O Terraform mostrará os recursos que serão criados ou modificados.

### 7. Criar a infraestrutura

```powershell
terraform apply
```

Quando solicitado, confirme digitando:

```text
yes
```

Após a criação dos recursos, o Terraform exibirá o endereço IP público da instância EC2.

Também é possível consultar o IP com:

```powershell
terraform output -raw ip_publico_ec2
```

## Acessando a aplicação

No PowerShell, obtenha o endereço IP da EC2:

```powershell
$ip = terraform output -raw ip_publico_ec2
```

### Testando a API de Produtos

Execute:

```powershell
Invoke-RestMethod "http://$ip/produtos"
```

Também é possível acessar pelo navegador:

```text
http://IP_PUBLICO/produtos
```

A API deverá retornar a lista de produtos cadastrados.

## Testando o fluxo de pedidos

Primeiro obtenha o IP:

```powershell
$ip = terraform output -raw ip_publico_ec2
```

Depois envie um pedido:

```powershell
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

Depois da requisição:

1. A API Flask recebe o pedido.
2. A EC2 envia a mensagem para o Amazon SQS.
3. A fila `pedidos-a-processar` recebe a mensagem.
4. O SQS aciona a AWS Lambda.
5. A Lambda processa a mensagem.
6. O resultado é registrado no CloudWatch Logs.

## Evidências

### 1. Terraform

Infraestrutura provisionada e gerenciada através do Terraform.

![Terraform](docs/terraform.png)

---

### 2. API de Produtos

Endpoint `/produtos` executando na instância EC2 e retornando os produtos cadastrados.

![API Produtos](docs/api-produtos.png)

---

### 3. API de Pedidos

Requisição `POST /pedidos` realizada com sucesso.

A API retorna:

```text
pedido recebido!
```

![API Pedidos](docs/api-pedidos.png)

---

### 4. Amazon SQS

Fila utilizada para comunicação assíncrona entre a API e a função Lambda:

```text
pedidos-a-processar
```

![Amazon SQS](docs/sqs.png)

---

### 5. Trigger SQS → Lambda

A fila Amazon SQS está configurada como trigger da função AWS Lambda.

O trigger encontra-se com status:

```text
Enabled
```

![SQS Lambda Trigger](docs/sqs-trigger-lambda.png)

---

### 6. AWS Lambda e CloudWatch Logs

Após o envio de um pedido, a função Lambda é executada automaticamente.

O CloudWatch registra o processamento da mensagem:

```text
Pedido recebido: {"produto": "Teclado", "quantidade": 2}
```

![CloudWatch](docs/cloud_watch.png)

## Recursos provisionados

O Terraform é responsável pela criação dos principais componentes da infraestrutura:

### Rede

- VPC
- Subnet pública
- Internet Gateway
- Route Table
- Associação da Route Table com a Subnet

### Segurança

- Security Group
- Regra HTTP na porta `80`
- Regra SSH na porta `22`
- IAM Role para EC2
- IAM Role para Lambda

### Aplicação

- Instância EC2 `t3.micro`
- Aplicação Flask
- Serviço systemd para inicialização automática da API

### Mensageria

- Amazon SQS
- Fila `pedidos-a-processar`

### Processamento

- AWS Lambda
- Trigger SQS → Lambda
- CloudWatch Logs

## Variáveis Terraform

O projeto utiliza variáveis para evitar valores fixos espalhados pela infraestrutura.

Entre elas:

```text
E_commerce
regiao
cidr_vpc
cidr_subnet
```

Os valores padrão estão definidos no arquivo:

```text
variables.tf
```

## Segurança

A instância EC2 não utiliza credenciais AWS armazenadas diretamente no código.

O acesso ao Amazon SQS é realizado através de uma **IAM Role associada à EC2**.

A EC2 possui permissão para:

```text
sqs:SendMessage
```

A Lambda possui as permissões necessárias para consumir mensagens da fila e registrar logs no CloudWatch.

Arquivos locais do Terraform que podem conter informações sensíveis ou desnecessárias não são enviados ao repositório através das regras definidas no `.gitignore`.

Entre eles:

```text
.terraform/
*.tfstate
*.tfstate.*
*.tfvars
tfplan
lambda/*.zip
```

## Resultado

A infraestrutura implementa com sucesso o fluxo proposto:

```text
Usuário → EC2 (API Flask) → Amazon SQS → AWS Lambda → CloudWatch Logs
```

A API de produtos permite consultar os produtos disponíveis.

A API de pedidos recebe uma requisição HTTP, envia o pedido para uma fila Amazon SQS e retorna a confirmação ao usuário.

A comunicação entre a API e o processamento do pedido ocorre de forma assíncrona.

A AWS Lambda é acionada automaticamente pelo SQS e registra o pedido processado no Amazon CloudWatch Logs.

Toda a infraestrutura é criada e gerenciada através do Terraform.

## Destruindo a infraestrutura

Após finalizar os testes e a avaliação, os recursos provisionados podem ser removidos com:

```powershell
terraform destroy
```

Quando solicitado, confirme digitando:

```text
yes
```

O Terraform removerá os recursos gerenciados pelo projeto, evitando manter infraestrutura AWS desnecessária em execução.
