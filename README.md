# Impressora Virtual NFCe

Uma impressora virtual desenvolvida em Flutter para testes de impressão de documentos fiscais, especialmente NFCe (Nota Fiscal de Consumidor Eletrônica). Ideal para desenvolvedores que precisam testar layouts de impressão sem ter uma impressora física.

## 🚀 Características

- **Servidor de Rede**: Recebe documentos via TCP/IP, compatível com sistemas como o Navi
- **Suporte Múltiplos Formatos**: 
  - XML NFCe/NFe
  - Comandos ESC/POS
  - Texto simples (RAW)
  - DANFE
- **Simulação de Bobinas**: Suporte para bobinas de 56mm e 88mm
- **Visualização em Tempo Real**: Dashboard com diferentes modos de visualização
- **Exportação PDF**: Converte documentos recebidos para PDF
- **Interface Desktop**: Aplicação nativa para Windows, macOS e Linux

## 📋 Pré-requisitos

- Flutter SDK 3.3.4 ou superior
- Dart SDK
- Windows 10/11, macOS 10.14+ ou Linux

## 🛠️ Instalação

1. Clone o repositório:
```bash
git clone <url-do-repositorio>
cd virtual_printer
```

2. Instale as dependências:
```bash
flutter pub get
```

3. Execute a aplicação:
```bash
flutter run -d windows  # Para Windows
flutter run -d macos    # Para macOS
flutter run -d linux    # Para Linux
```

## 🔧 Configuração

### Configuração Básica
1. Abra a aplicação
2. Clique em "Configurações" na barra lateral
3. Configure:
   - **IP**: Endereço IP do servidor (padrão: 127.0.0.1)
   - **Porta**: Porta TCP (padrão: 9100)
   - **Nome**: Nome da impressora virtual
   - **Bobina**: Tamanho padrão (56mm ou 88mm)

### Configuração no Navi App
Para usar com o sistema Navi:

1. Vá para Configurações → Impressora
2. Selecione "Impressora de Rede"
3. Configure:
   - **IP**: O mesmo IP configurado na impressora virtual
   - **Porta**: A mesma porta configurada na impressora virtual
   - **Tipo**: ESC/POS ou compatível

## 📖 Como Usar

### Iniciando o Servidor
1. Abra a Impressora Virtual
2. Clique em "Iniciar Servidor"
3. O servidor ficará ativo e aguardando conexões

### Enviando Documentos
- Configure seu sistema (Navi, PDV, etc.) para enviar para o IP/porta da impressora virtual
- Os documentos aparecerão automaticamente na lista
- Clique em um documento para visualizá-lo

### Modos de Visualização
- **Preview**: Visualização básica com metadados
- **NFCe**: Renderização formatada como cupom fiscal
- **Raw**: Visualização do conteúdo bruto com comandos ESC/POS

### Exportação
- Clique no ícone PDF para exportar o documento
- Clique no ícone de impressão para imprimir fisicamente
- Use o ícone de cópia para copiar o conteúdo

## 🏗️ Arquitetura

```
lib/
├── models/           # Modelos de dados
├── services/         # Lógica de negócio
├── widgets/          # Componentes de UI
├── screens/          # Telas da aplicação
└── utils/           # Utilitários
```

### Componentes Principais

- **NetworkPrinterServer**: Servidor TCP que recebe documentos
- **DocumentParser**: Processa XML NFCe e extrai informações
- **VirtualPrinterProvider**: Gerenciamento de estado
- **PdfExportService**: Exportação para PDF

## 🧪 Testando

Execute os testes:
```bash
flutter test
```

Para testar manualmente:
1. Use a funcionalidade "Enviar Teste" nas configurações
2. Ou configure um sistema real para enviar para a impressora virtual

## 🔍 Formatos Suportados

### XML NFCe/NFe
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

### Comandos ESC/POS
A impressora virtual interpreta comandos básicos:
- `\x1B\x45\x01` - Negrito
- `\x1B\x21\x10` - Fonte grande
- `\x1B\x61\x01` - Centralizar texto

## 🤝 Contribuindo

1. Faça um fork do projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

## 📝 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para detalhes.

## 🐛 Problemas Conhecidos

- A fonte monospace pode não estar disponível em todos os sistemas
- Alguns comandos ESC/POS avançados não são suportados
- A impressão física depende dos drivers instalados no sistema

## 📞 Suporte

Para dúvidas e suporte:
- Abra uma issue no repositório
- Consulte a documentação do Flutter
- Verifique os logs da aplicação para debugging

## 🔄 Changelog

### v1.0.0
- Implementação inicial
- Suporte a NFCe e comandos ESC/POS
- Interface desktop completa
- Exportação PDF
- Servidor TCP/IP

---

Desenvolvido com ❤️ usando Flutter