import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/virtual_printer_provider.dart';
import '../models/print_document.dart';

class Sidebar extends StatelessWidget {
  final VoidCallback onConfigPressed;
  final bool showConfig;

  const Sidebar({
    super.key,
    required this.onConfigPressed,
    required this.showConfig,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<VirtualPrinterProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey, width: 0.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.print, size: 24, color: Colors.blue),
                      const SizedBox(width: 8),
                      const Text(
                        'Impressora Virtual',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildStatusIndicator(provider),
                ],
              ),
            ),

            // Server controls
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton.icon(
                    onPressed: provider.isServerRunning 
                        ? () => provider.stopServer()
                        : () => provider.startServer(),
                    icon: Icon(
                      provider.isServerRunning ? Icons.stop : Icons.play_arrow,
                    ),
                    label: Text(
                      provider.isServerRunning ? 'Parar Servidor' : 'Iniciar Servidor',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: provider.isServerRunning 
                          ? Colors.red 
                          : Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: onConfigPressed,
                    icon: const Icon(Icons.settings),
                    label: const Text('Configurações'),
                  ),
                ],
              ),
            ),

            // Statistics
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey, width: 0.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estatísticas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildStatItem(
                    'Total de Documentos',
                    provider.documentCount.toString(),
                    Icons.description,
                  ),
                  const SizedBox(height: 8),
                  _buildDocumentTypeStats(provider),
                ],
              ),
            ),

            // Actions
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      onPressed: provider.documents.isNotEmpty
                          ? () => _showClearConfirmation(context, provider)
                          : null,
                      icon: const Icon(Icons.clear_all),
                      label: const Text('Limpar Documentos'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatusIndicator(VirtualPrinterProvider provider) {
    final isRunning = provider.isServerRunning;
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: isRunning ? Colors.green : Colors.red,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          isRunning 
              ? 'Servidor Ativo - ${provider.config.ip}:${provider.config.port}'
              : 'Servidor Parado',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentTypeStats(VirtualPrinterProvider provider) {
    final stats = provider.getDocumentStats();
    if (stats.isEmpty) return const SizedBox.shrink();

    return Column(
      children: stats.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: _buildStatItem(
            _getDocumentTypeName(entry.key),
            entry.value.toString(),
            _getDocumentTypeIcon(entry.key),
          ),
        );
      }).toList(),
    );
  }

  String _getDocumentTypeName(DocumentType type) {
    switch (type) {
      case DocumentType.nfce:
        return 'NFCe';
      case DocumentType.nfe:
        return 'NFe';
      case DocumentType.cupom:
        return 'Cupom';
      case DocumentType.danfe:
        return 'DANFE';
      case DocumentType.xml:
        return 'XML';
      case DocumentType.raw:
        return 'Raw';
    }
  }

  IconData _getDocumentTypeIcon(DocumentType type) {
    switch (type) {
      case DocumentType.nfce:
      case DocumentType.nfe:
        return Icons.receipt_long;
      case DocumentType.cupom:
        return Icons.receipt;
      case DocumentType.danfe:
        return Icons.description;
      case DocumentType.xml:
        return Icons.code;
      case DocumentType.raw:
        return Icons.text_snippet;
    }
  }

  void _showClearConfirmation(BuildContext context, VirtualPrinterProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar Documentos'),
        content: Text(
          'Tem certeza que deseja limpar todos os ${provider.documentCount} documentos recebidos?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.clearDocuments();
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
  }
}
