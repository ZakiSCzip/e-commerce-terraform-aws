import json

def handler(event, context):
    # cada registro do evento = uma mensagem da fila
    for record in event["Records"]:
        print("Pedido recebido:", record["body"])  # vira log no CloudWatch