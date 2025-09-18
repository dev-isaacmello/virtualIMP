import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/virtual_printer_provider.dart';
import '../models/print_document.dart';

class DocumentList extends StatelessWidget {
  final bool isCompact;

  const DocumentList({
    super.key,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<VirtualPrinterProvider>(
      builder: (context, provider, child) {
        if (provider.documents.isEmpty) {
          return _buildEmptyState();
        }

        return Column(
          children: [
            if (!isCompact) _buildHeader(provider),
            Expanded(
              child: ListView.builder(
                itemCount: provider.documents.length,
                itemBuilder: (context, index) {
                  final document = provider.documents[index];
                  return _buildDocumentTile(
                    context,
                    document,
                    provider,
                    isCompact,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Nenhum documento recebido',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Inicie o servidor e envie documentos para impressão',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(VirtualPrinterProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          const Text(
            'Documentos Recebidos',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Chip(
            label: Text('${provider.documentCount}'),
            backgroundColor: Colors.blue[100],
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentTile(
    BuildContext context,
    PrintDocument document,
    VirtualPrinterProvider provider,
    bool compact,
  ) {
    final isSelected = provider.selectedDocument?.id == document.id;
    final dateFormat = DateFormat('dd/MM/yy HH:mm:ss');
    
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue[50] : null,
        border: Border(
          left: BorderSide(
            color: isSelected ? Colors.blue : Colors.transparent,
            width: 3,
          ),
        ),
      ),
      child: ListTile(
        dense: compact,
        leading: _buildDocumentIcon(document.type),
        title: Text(
          _getDocumentTitle(document),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${document.sourceIP}:${document.sourcePort}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            Text(
              dateFormat.format(document.receivedAt),
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[500],
              ),
            ),
            if (!compact && document.metadata != null)
              _buildMetadataPreview(document.metadata!),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleMenuAction(
            context,
            value,
            document,
            provider,
          ),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'view',
              child: Row(
                children: [
                  Icon(Icons.visibility, size: 16),
                  SizedBox(width: 8),
                  Text('Visualizar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'export',
              child: Row(
                children: [
                  Icon(Icons.download, size: 16),
                  SizedBox(width: 8),
                  Text('Exportar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 16, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Excluir', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
        onTap: () => provider.selectDocument(document),
      ),
    );
  }

  Widget _buildDocumentIcon(DocumentType type) {
    IconData iconData;
    Color color;

    switch (type) {
      case DocumentType.nfce:
        iconData = Icons.receipt_long;
        color = Colors.green;
        break;
      case DocumentType.nfe:
        iconData = Icons.receipt_long;
        color = Colors.blue;
        break;
      case DocumentType.cupom:
        iconData = Icons.receipt;
        color = Colors.orange;
        break;
      case DocumentType.danfe:
        iconData = Icons.description;
        color = Colors.purple;
        break;
      case DocumentType.xml:
        iconData = Icons.code;
        color = Colors.teal;
        break;
      case DocumentType.raw:
        iconData = Icons.text_snippet;
        color = Colors.grey;
        break;
    }

    return CircleAvatar(
      backgroundColor: color.withOpacity(0.1),
      child: Icon(iconData, color: color, size: 20),
    );
  }

  String _getDocumentTitle(PrintDocument document) {
    if (document.metadata != null) {
      final metadata = document.metadata!;
      
      if (metadata.containsKey('numeroNota') && metadata.containsKey('serie')) {
        return '${document.type.name.toUpperCase()} ${metadata['serie']}/${metadata['numeroNota']}';
      }
      
      if (metadata.containsKey('razaoSocial')) {
        return '${document.type.name.toUpperCase()} - ${metadata['razaoSocial']}';
      }
    }

    return '${document.type.name.toUpperCase()} - ${document.id.substring(0, 8)}';
  }

  Widget _buildMetadataPreview(Map<String, dynamic> metadata) {
    final entries = <Widget>[];
    
    if (metadata.containsKey('valorTotal')) {
      entries.add(
        Text(
          'Total: R\$ ${(metadata['valorTotal'] as double).toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 11,
            color: Colors.green[700],
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    
    if (metadata.containsKey('quantidadeItens')) {
      entries.add(
        Text(
          '${metadata['quantidadeItens']} itens',
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      );
    }

    if (entries.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 8,
        children: entries,
      ),
    );
  }

  void _handleMenuAction(
    BuildContext context,
    String action,
    PrintDocument document,
    VirtualPrinterProvider provider,
  ) {
    switch (action) {
      case 'view':
        provider.selectDocument(document);
        break;
      case 'export':
        _exportDocument(context, document);
        break;
      case 'delete':
        _showDeleteConfirmation(context, document, provider);
        break;
    }
  }

  void _exportDocument(BuildContext context, PrintDocument document) {
    // TODO: Implementar exportação
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Funcionalidade de exportação em desenvolvimento'),
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    PrintDocument document,
    VirtualPrinterProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Documento'),
        content: const Text('Tem certeza que deseja excluir este documento?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.removeDocument(document);
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}
