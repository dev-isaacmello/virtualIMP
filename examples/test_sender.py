#!/usr/bin/env python3
"""
Script de teste para enviar documentos para a Impressora Virtual NFCe.
Simula o comportamento do Navi App enviando dados via TCP.
"""

import socket
import sys
import time
import os

def send_document(host='127.0.0.1', port=9100, file_path=None, content=None):
    """
    Envia um documento para a impressora virtual via TCP.
    
    Args:
        host (str): IP do servidor da impressora virtual
        port (int): Porta do servidor
        file_path (str): Caminho para o arquivo a ser enviado
        content (str): Conteúdo direto a ser enviado
    """
    try:
        # Conecta ao servidor
        print(f"Conectando em {host}:{port}...")
        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        sock.settimeout(10)  # Timeout de 10 segundos
        sock.connect((host, port))
        print("Conectado com sucesso!")
        
        # Determina o conteúdo a ser enviado
        if file_path:
            if not os.path.exists(file_path):
                print(f"Erro: Arquivo '{file_path}' não encontrado!")
                return False
                
            with open(file_path, 'r', encoding='utf-8') as f:
                data = f.read()
            print(f"Enviando arquivo: {file_path}")
        elif content:
            data = content
            print("Enviando conteúdo direto...")
        else:
            print("Erro: Nenhum conteúdo ou arquivo especificado!")
            return False
        
        # Envia os dados
        data_bytes = data.encode('utf-8')
        print(f"Tamanho dos dados: {len(data_bytes)} bytes")
        
        sock.sendall(data_bytes)
        print("Dados enviados!")
        
        # Aguarda resposta
        try:
            response = sock.recv(1024).decode('utf-8').strip()
            print(f"Resposta do servidor: {response}")
        except socket.timeout:
            print("Nenhuma resposta recebida (timeout)")
        
        sock.close()
        print("Conexão fechada.")
        return True
        
    except socket.error as e:
        print(f"Erro de conexão: {e}")
        return False
    except Exception as e:
        print(f"Erro inesperado: {e}")
        return False

def send_test_nfce(host='127.0.0.1', port=9100):
    """Envia um XML NFCe de teste."""
    script_dir = os.path.dirname(os.path.abspath(__file__))
    nfce_file = os.path.join(script_dir, 'nfce_example.xml')
    
    if os.path.exists(nfce_file):
        return send_document(host, port, file_path=nfce_file)
    else:
        print(f"Arquivo de exemplo não encontrado: {nfce_file}")
        return False

def send_test_escpos(host='127.0.0.1', port=9100):
    """Envia um cupom ESC/POS de teste."""
    escpos_content = """
\x1B\x40           # Reset da impressora
\x1B\x61\x01       # Centralizar
\x1B\x45\x01       # Negrito ON
LOJA TESTE
\x1B\x45\x00       # Negrito OFF
Rua das Flores, 123
Centro - São Paulo - SP
CNPJ: 12.345.678/0001-90
\x1B\x61\x00       # Alinhar à esquerda

\x1B\x2D\x01       # Sublinhado ON
CUPOM FISCAL
\x1B\x2D\x00       # Sublinhado OFF

001  PRODUTO TESTE 1
     2.000 UN x 15,50     31,00

002  PRODUTO TESTE 2  
     1.000 UN x 25,00     25,00

003  PRODUTO COM DESCONTO
     3.000 UN x 10,00     30,00
     Desconto            -5,00

\x1B\x2D\x01
TOTAL                    81,00
\x1B\x2D\x00

Dinheiro                 81,00

\x1B\x61\x01       # Centralizar
Obrigado pela preferência!

\x1B\x6D          # Cortar papel
"""
    
    return send_document(host, port, content=escpos_content)

def send_test_raw(host='127.0.0.1', port=9100):
    """Envia texto simples de teste."""
    raw_content = """
IMPRESSORA VIRTUAL - TESTE
==========================

Este é um teste de documento RAW.
Texto simples sem formatação especial.

Data: 18/09/2024 17:48:00
Origem: Script de Teste Python

Linhas de teste:
- Linha 1
- Linha 2
- Linha 3

Fim do documento de teste.
"""
    
    return send_document(host, port, content=raw_content)

def main():
    """Função principal com menu interativo."""
    if len(sys.argv) < 2:
        print("Uso: python test_sender.py <comando> [host] [port]")
        print("\nComandos disponíveis:")
        print("  nfce     - Envia XML NFCe de exemplo")
        print("  escpos   - Envia cupom ESC/POS de teste")
        print("  raw      - Envia texto simples")
        print("  file <path> - Envia arquivo específico")
        print("\nExemplos:")
        print("  python test_sender.py nfce")
        print("  python test_sender.py nfce 192.168.1.100 9100")
        print("  python test_sender.py file meu_arquivo.xml")
        return
    
    command = sys.argv[1].lower()
    host = sys.argv[2] if len(sys.argv) > 2 else '127.0.0.1'
    
    # Tenta converter a porta, se fornecida
    try:
        port = int(sys.argv[3]) if len(sys.argv) > 3 else 9100
    except ValueError:
        print("Erro: Porta deve ser um número!")
        return
    
    print(f"=== TESTE IMPRESSORA VIRTUAL NFCe ===")
    print(f"Servidor: {host}:{port}")
    print(f"Comando: {command}")
    print("-" * 40)
    
    success = False
    
    if command == 'nfce':
        success = send_test_nfce(host, port)
    elif command == 'escpos':
        success = send_test_escpos(host, port)
    elif command == 'raw':
        success = send_test_raw(host, port)
    elif command == 'file':
        if len(sys.argv) < 3:
            print("Erro: Especifique o caminho do arquivo!")
            return
        file_path = sys.argv[2]
        # Reajusta host e port se fornecidos após o arquivo
        if len(sys.argv) > 3:
            host = sys.argv[3]
        if len(sys.argv) > 4:
            try:
                port = int(sys.argv[4])
            except ValueError:
                print("Erro: Porta deve ser um número!")
                return
        success = send_document(host, port, file_path=file_path)
    else:
        print(f"Comando desconhecido: {command}")
        return
    
    print("-" * 40)
    if success:
        print("✅ Teste concluído com sucesso!")
    else:
        print("❌ Teste falhou!")
        print("\nVerifique se:")
        print("- A Impressora Virtual está rodando")
        print("- O servidor está ativo")
        print("- O IP e porta estão corretos")
        print("- Não há firewall bloqueando a conexão")

if __name__ == "__main__":
    main()
