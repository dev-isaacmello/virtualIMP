import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/virtual_printer_provider.dart';
import '../models/printer_config.dart';
import '../models/print_document.dart';

class ConfigPanel extends StatefulWidget {
  const ConfigPanel({super.key});

  @override
  State<ConfigPanel> createState() => _ConfigPanelState();
}

class _ConfigPanelState extends State<ConfigPanel> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ipController;
  late TextEditingController _portController;
  late TextEditingController _nameController;
  late bool _isActive;
  late PaperSize _defaultPaperSize;

  @override
  void initState() {
    super.initState();
    final provider = context.read<VirtualPrinterProvider>();
    final config = provider.config;
    
    _ipController = TextEditingController(text: config.ip);
    _portController = TextEditingController(text: config.port.toString());
    _nameController = TextEditingController(text: config.name);
    _isActive = config.isActive;
    _defaultPaperSize = config.defaultPaperSize;
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildServerConfig(),
                  const SizedBox(height: 32),
                  _buildPrinterConfig(),
                  const SizedBox(height: 32),
                  _buildTestSection(),
                  const SizedBox(height: 32),
                  _buildInfoSection(),
                ],
              ),
            ),
          ),
          _buildActions(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Icon(Icons.settings, size: 32),
        const SizedBox(width: 16),
        const Text(
          'Configurações da Impressora Virtual',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        Consumer<VirtualPrinterProvider>(
          builder: (context, provider, child) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: provider.isServerRunning ? Colors.green[100] : Colors.red[100],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: provider.isServerRunning ? Colors.green : Colors.red,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: provider.isServerRunning ? Colors.green : Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    provider.isServerRunning ? 'Servidor Ativo' : 'Servidor Parado',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: provider.isServerRunning ? Colors.green[800] : Colors.red[800],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildServerConfig() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Configurações de Rede',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _ipController,
                      decoration: const InputDecoration(
                        labelText: 'Endereço IP',
                        hintText: '127.0.0.1',
                        prefixIcon: Icon(Icons.computer),
                        border: OutlineInputBorder(),
                      ),
                      validator: _validateIP,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _portController,
                      decoration: const InputDecoration(
                        labelText: 'Porta',
                        hintText: '9100',
                        prefixIcon: Icon(Icons.network_check),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: _validatePort,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nome da Impressora',
                  hintText: 'Impressora Virtual',
                  prefixIcon: Icon(Icons.print),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nome é obrigatório';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              SwitchListTile(
                title: const Text('Servidor Ativo'),
                subtitle: const Text('Ativar/desativar o servidor de impressão'),
                value: _isActive,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrinterConfig() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Configurações de Impressão',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            const Text(
              'Tamanho Padrão da Bobina',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            
            SegmentedButton<PaperSize>(
              segments: PaperSize.values.map((size) {
                return ButtonSegment(
                  value: size,
                  label: Text(size.displayName),
                  icon: Icon(
                    Icons.receipt,
                    size: size == PaperSize.mm56 ? 16 : 20,
                  ),
                );
              }).toList(),
              selected: {_defaultPaperSize},
              onSelectionChanged: (sizes) {
                if (sizes.isNotEmpty) {
                  setState(() {
                    _defaultPaperSize = sizes.first;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Teste de Conexão',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Teste a conexão enviando um documento de exemplo',
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Endpoint: ${_ipController.text}:${_portController.text}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _sendTestDocument,
                  icon: const Icon(Icons.send),
                  label: const Text('Enviar Teste'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informações de Uso',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildInfoItem(
              Icons.info_outline,
              'Compatibilidade',
              'Suporta impressoras ESC/POS e protocolos de rede TCP',
            ),
            const SizedBox(height: 12),
            
            _buildInfoItem(
              Icons.description_outlined,
              'Formatos Suportados',
              'XML NFCe, NFe, comandos ESC/POS, texto simples',
            ),
            const SizedBox(height: 12),
            
            _buildInfoItem(
              Icons.print_outlined,
              'Bobinas',
              'Suporte para bobinas de 56mm e 88mm',
            ),
            const SizedBox(height: 12),
            
            _buildInfoItem(
              Icons.network_check_outlined,
              'Configuração no Navi',
              'Use o IP e porta configurados nas configurações de impressora',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.blue),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        OutlinedButton(
          onPressed: _resetToDefaults,
          child: const Text('Restaurar Padrões'),
        ),
        const SizedBox(width: 16),
        Consumer<VirtualPrinterProvider>(
          builder: (context, provider, child) {
            return ElevatedButton.icon(
              onPressed: provider.isServerRunning ? null : _saveConfig,
              icon: const Icon(Icons.save),
              label: const Text('Salvar Configurações'),
            );
          },
        ),
      ],
    );
  }

  String? _validateIP(String? value) {
    if (value == null || value.isEmpty) {
      return 'IP é obrigatório';
    }
    
    final parts = value.split('.');
    if (parts.length != 4) {
      return 'Formato de IP inválido';
    }
    
    for (final part in parts) {
      final num = int.tryParse(part);
      if (num == null || num < 0 || num > 255) {
        return 'Formato de IP inválido';
      }
    }
    
    return null;
  }

  String? _validatePort(String? value) {
    if (value == null || value.isEmpty) {
      return 'Porta é obrigatória';
    }
    
    final port = int.tryParse(value);
    if (port == null || port < 1 || port > 65535) {
      return 'Porta deve estar entre 1 e 65535';
    }
    
    return null;
  }

  void _resetToDefaults() {
    setState(() {
      _ipController.text = PrinterConfig.defaultConfig.ip;
      _portController.text = PrinterConfig.defaultConfig.port.toString();
      _nameController.text = PrinterConfig.defaultConfig.name;
      _isActive = PrinterConfig.defaultConfig.isActive;
      _defaultPaperSize = PrinterConfig.defaultConfig.defaultPaperSize;
    });
  }

  void _saveConfig() async {
    if (!_formKey.currentState!.validate()) return;

    final newConfig = PrinterConfig(
      ip: _ipController.text.trim(),
      port: int.parse(_portController.text.trim()),
      name: _nameController.text.trim(),
      isActive: _isActive,
      defaultPaperSize: _defaultPaperSize,
    );

    try {
      await context.read<VirtualPrinterProvider>().updateConfig(newConfig);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Configurações salvas com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar configurações: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _sendTestDocument() {
    final testXml = '''<?xml version="1.0" encoding="UTF-8"?>
<nfeProc xmlns="http://www.portalfiscal.inf.br/nfe" versao="4.00">
  <NFe xmlns="http://www.portalfiscal.inf.br/nfe">
    <infNFe Id="NFe35200714200166000187650010000000001123456789" versao="4.00">
      <ide>
        <cUF>35</cUF>
        <cNF>12345678</cNF>
        <natOp>Venda</natOp>
        <mod>65</mod>
        <serie>1</serie>
        <nNF>1</nNF>
        <dhEmi>2024-09-18T17:48:00-03:00</dhEmi>
        <tpNF>1</tpNF>
        <idDest>1</idDest>
        <cMunFG>3550308</cMunFG>
        <tpImp>4</tpImp>
        <tpEmis>1</tpEmis>
        <cDV>9</cDV>
        <tpAmb>2</tpAmb>
        <finNFe>1</finNFe>
        <indFinal>1</indFinal>
        <indPres>1</indPres>
      </ide>
      <emit>
        <CNPJ>14200166000187</CNPJ>
        <xNome>EMPRESA TESTE LTDA</xNome>
        <xFant>Loja Teste</xFant>
        <enderEmit>
          <xLgr>RUA TESTE</xLgr>
          <nro>123</nro>
          <xBairro>CENTRO</xBairro>
          <cMun>3550308</cMun>
          <xMun>SAO PAULO</xMun>
          <UF>SP</UF>
          <CEP>01000000</CEP>
        </enderEmit>
        <IE>123456789012</IE>
        <CRT>3</CRT>
      </emit>
      <det nItem="1">
        <prod>
          <cProd>001</cProd>
          <cEAN/>
          <xProd>PRODUTO TESTE</xProd>
          <NCM>12345678</NCM>
          <CFOP>5102</CFOP>
          <uCom>UN</uCom>
          <qCom>1.0000</qCom>
          <vUnCom>10.00</vUnCom>
          <vProd>10.00</vProd>
          <cEANTrib/>
          <uTrib>UN</uTrib>
          <qTrib>1.0000</qTrib>
          <vUnTrib>10.00</vUnTrib>
          <indTot>1</indTot>
        </prod>
        <imposto>
          <ICMS>
            <ICMS00>
              <orig>0</orig>
              <CST>00</CST>
              <modBC>3</modBC>
              <vBC>10.00</vBC>
              <pICMS>18.00</pICMS>
              <vICMS>1.80</vICMS>
            </ICMS00>
          </ICMS>
        </imposto>
      </det>
      <total>
        <ICMSTot>
          <vBC>10.00</vBC>
          <vICMS>1.80</vICMS>
          <vICMSDeson>0.00</vICMSDeson>
          <vFCP>0.00</vFCP>
          <vBCST>0.00</vBCST>
          <vST>0.00</vST>
          <vFCPST>0.00</vFCPST>
          <vFCPSTRet>0.00</vFCPSTRet>
          <vProd>10.00</vProd>
          <vFrete>0.00</vFrete>
          <vSeg>0.00</vSeg>
          <vDesc>0.00</vDesc>
          <vII>0.00</vII>
          <vIPI>0.00</vIPI>
          <vIPIDevol>0.00</vIPIDevol>
          <vPIS>0.00</vPIS>
          <vCOFINS>0.00</vCOFINS>
          <vOutro>0.00</vOutro>
          <vNF>10.00</vNF>
        </ICMSTot>
      </total>
      <transp>
        <modFrete>9</modFrete>
      </transp>
      <pag>
        <detPag>
          <tPag>01</tPag>
          <vPag>10.00</vPag>
        </detPag>
      </pag>
    </infNFe>
  </NFe>
</nfeProc>''';

    // Simula o recebimento de um documento de teste
    final testDocument = PrintDocument(
      type: DocumentType.nfce,
      content: testXml,
      sourceIP: '127.0.0.1',
      sourcePort: 0,
      metadata: {
        'isTest': true,
        'testType': 'config_panel',
      },
    );

    context.read<VirtualPrinterProvider>().selectDocument(testDocument);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Documento de teste criado!'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
