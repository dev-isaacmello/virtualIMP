# 📖 Guia de Uso - Impressora Virtual NFCe

## 🚀 Início Rápido

### 1. Executando a Aplicação

```bash
# Clone o projeto
git clone <url-do-repositorio>
cd virtual_printer

# Instale dependências
flutter pub get

# Execute em modo debug
flutter run -d windows

# Ou compile para release
flutter build windows --release
./build/windows/runner/Release/virtual_printer.exe
```

### 2. Configuração Inicial

1. **Inicie a aplicação**
2. **Configure o servidor**:
   - IP: `127.0.0.1` (local) ou IP da máquina na rede
   - Porta: `9100` (padrão para impressoras) ou qualquer porta livre
3. **Inicie o servidor** clicando em "Iniciar Servidor"

## 🔧 Configuração no Sistema Navi

### Passo a Passo

1. **No Navi App**:
   - Vá para `Menu → Administrativo → Configurações → Impressora`
   - Selecione "Impressora de Rede"
   - Configure:
     - **IP**: O IP onde a Impressora Virtual está rodando
     - **Porta**: A porta configurada (ex: 9100)
     - **Modelo**: ESC/POS genérica ou compatível

2. **Teste a Conexão**:
   - Use a função "Testar Impressora" no Navi
   - Ou imprima uma NFCe de teste

## 📄 Tipos de Documentos Suportados

### 1. NFCe (XML)
```xml
<?xml version="1.0" encoding="UTF-8"?>
<nfeProc xmlns="http://www.portalfiscal.inf.br/nfe">
  <NFe>
    <infNFe Id="NFe...">
      <!-- Conteúdo da NFe -->
    </infNFe>
  </NFe>
</nfeProc>
```

**Características**:
- Parser automático de XML
- Extração de dados fiscais
- Formatação como cupom fiscal
- Suporte a QR Code

### 2. Comandos ESC/POS
```
\x1B\x40           # Reset
\x1B\x45\x01       # Negrito ON
TEXTO EM NEGRITO
\x1B\x45\x00       # Negrito OFF
\x1B\x61\x01       # Centralizar
TEXTO CENTRALIZADO
```

**Comandos Suportados**:
- `\x1B\x45\x01/\x00` - Negrito ON/OFF
- `\x1B\x21\x10/\x20` - Fonte grande
- `\x1B\x61\x01/\x00` - Centralizar/Esquerda
- `\x1B\x2D\x01/\x00` - Sublinhado ON/OFF

### 3. Texto Simples (RAW)
- Qualquer texto sem formatação
- Preserva quebras de linha
- Ideal para recibos simples

## 🎨 Modos de Visualização

### Preview Mode
- Visualização básica com metadados
- Mostra informações extraídas do documento
- Conteúdo raw preservado

### NFCe Mode
- Renderização formatada como cupom fiscal
- Layout similar à impressão real
- Cabeçalho, itens, totais e rodapé

### Raw Mode
- Visualização do conteúdo bruto
- Interpretação de comandos ESC/POS
- Simulação de impressora térmica

## 📏 Tamanhos de Bobina

### Bobina 56mm
- Largura: ~32 caracteres
- Ideal para cupons compactos
- Fonte menor para melhor aproveitamento

### Bobina 88mm
- Largura: ~48 caracteres
- Formato mais confortável
- Fonte padrão

## 🔧 Testando a Impressora

### Usando o Script Python
```bash
cd examples/

# Teste NFCe
python test_sender.py nfce

# Teste ESC/POS
python test_sender.py escpos

# Teste arquivo específico
python test_sender.py file meu_arquivo.xml

# Teste com IP/porta específicos
python test_sender.py nfce 192.168.1.100 9100
```

### Usando Telnet
```bash
telnet 127.0.0.1 9100
# Digite o conteúdo e pressione Enter
```

### Usando PowerShell
```powershell
$client = New-Object System.Net.Sockets.TcpClient("127.0.0.1", 9100)
$stream = $client.GetStream()
$data = [System.Text.Encoding]::UTF8.GetBytes("Teste de impressão")
$stream.Write($data, 0, $data.Length)
$client.Close()
```

## 📊 Monitoramento

### Dashboard
- **Lista de Documentos**: Todos os documentos recebidos
- **Estatísticas**: Contadores por tipo de documento
- **Status do Servidor**: Indicador visual do estado
- **Filtros**: Por tipo, data, origem

### Logs
- Servidor registra todas as conexões
- Erros de parsing são logados
- Informações de debug disponíveis

## 📤 Exportação

### PDF
- Converte documentos para PDF
- Mantém formatação da visualização
- Salva na pasta Downloads
- Preserva layout de bobina escolhido

### Impressão Física
- Usa sistema de impressão do SO
- Mantém formatação
- Permite seleção de impressora

### Cópia
- Copia conteúdo para clipboard
- Útil para análise manual
- Preserva formatação básica

## 🚨 Solução de Problemas

### Servidor Não Inicia
```
Erro: Address already in use
```
**Solução**: Mude a porta ou mate o processo que está usando a porta
```bash
netstat -ano | findstr :9100
taskkill /PID <PID> /F
```

### Documentos Não Aparecem
1. Verifique se o servidor está ativo
2. Confirme IP e porta
3. Teste com script Python
4. Verifique firewall

### Parsing de XML Falha
1. Verifique se é XML válido
2. Confirme se é NFCe/NFe padrão
3. Veja logs para detalhes do erro

### Formatação Incorreta
1. Verifique tamanho da bobina
2. Teste diferentes modos de visualização
3. Confirme comandos ESC/POS

## 🔗 Integração com Outros Sistemas

### PDVs Genéricos
Configure como impressora de rede ESC/POS:
- IP: IP da máquina com Impressora Virtual
- Porta: Porta configurada
- Modelo: ESC/POS genérica

### Sistemas Web
Use requisições HTTP POST para um wrapper:
```python
import requests
import socket

def send_to_virtual_printer(content, host='127.0.0.1', port=9100):
    sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    sock.connect((host, port))
    sock.sendall(content.encode('utf-8'))
    response = sock.recv(1024)
    sock.close()
    return response
```

### APIs REST
Crie um wrapper HTTP se necessário:
```python
from flask import Flask, request
app = Flask(__name__)

@app.route('/print', methods=['POST'])
def print_document():
    content = request.get_data(as_text=True)
    # Enviar para impressora virtual via TCP
    return "OK"
```

## 📝 Boas Práticas

### Desenvolvimento
1. **Sempre teste** com documentos reais antes de produção
2. **Configure logs** para debugging
3. **Use IPs fixos** em ambiente de produção
4. **Monitore** a performance com muitos documentos

### Produção
1. **Firewall**: Libere apenas as portas necessárias
2. **Backup**: Mantenha logs importantes
3. **Monitoramento**: Acompanhe status do servidor
4. **Documentação**: Mantenha configurações documentadas

### Troubleshooting
1. **Logs primeiro**: Sempre verifique os logs
2. **Teste isolado**: Use scripts de teste
3. **Rede**: Confirme conectividade
4. **Versões**: Mantenha dependências atualizadas

---

💡 **Dica**: Para ambientes de desenvolvimento, use `127.0.0.1`. Para testes em rede, use o IP real da máquina.
