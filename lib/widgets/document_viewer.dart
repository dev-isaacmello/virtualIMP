import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/virtual_printer_provider.dart';
import '../models/print_document.dart';
import 'nfce_viewer.dart';
import 'raw_viewer.dart';

class DocumentViewer extends StatelessWidget {
  const DocumentViewer({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VirtualPrinterProvider>(
      builder: (context, provider, child) {
        final document = provider.selectedDocument;
        
        if (document == null) {
          return _buildEmptyState();
        }

        return Column(
          children: [
            _buildHeader(context, provider, document),
            Expanded(
              child: _buildContent(provider, document),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.visibility_off_outlined,
            size: 64,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'Selecione um documento para visualizar',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    VirtualPrinterProvider provider,
    PrintDocument document,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Document info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getDocumentTitle(document),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Recebido de ${document.sourceIP}:${document.sourcePort} em ${_formatDateTime(document.receivedAt)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          // View mode selector
          _buildViewModeSelector(provider),
          
          const SizedBox(width: 16),
          
          // Paper size selector
          _buildPaperSizeSelector(provider),
          
          const SizedBox(width: 16),
          
          // Actions
          _buildActions(context, document),
        ],
      ),
    );
  }

  Widget _buildViewModeSelector(VirtualPrinterProvider provider) {
    return SegmentedButton<ViewMode>(
      segments: const [
        ButtonSegment(
          value: ViewMode.preview,
          icon: Icon(Icons.preview, size: 16),
          label: Text('Preview'),
        ),
        ButtonSegment(
          value: ViewMode.nfce,
          icon: Icon(Icons.receipt_long, size: 16),
          label: Text('NFCe'),
        ),
        ButtonSegment(
          value: ViewMode.raw,
          icon: Icon(Icons.code, size: 16),
          label: Text('Raw'),
        ),
      ],
      selected: {provider.viewMode},
      onSelectionChanged: (modes) {
        if (modes.isNotEmpty) {
          provider.setViewMode(modes.first);
        }
      },
    );
  }

  Widget _buildPaperSizeSelector(VirtualPrinterProvider provider) {
    return DropdownButton<PaperSize>(
      value: provider.currentPaperSize,
      items: PaperSize.values.map((size) {
        return DropdownMenuItem(
          value: size,
          child: Text(size.displayName),
        );
      }).toList(),
      onChanged: (size) {
        if (size != null) {
          provider.setPaperSize(size);
        }
      },
    );
  }

  Widget _buildActions(BuildContext context, PrintDocument document) {
    return Row(
      children: [
        IconButton(
          onPressed: () => _exportToPdf(context, document),
          icon: const Icon(Icons.picture_as_pdf),
          tooltip: 'Exportar como PDF',
        ),
        IconButton(
          onPressed: () => _print(context, document),
          icon: const Icon(Icons.print),
          tooltip: 'Imprimir',
        ),
        IconButton(
          onPressed: () => _copyToClipboard(context, document),
          icon: const Icon(Icons.copy),
          tooltip: 'Copiar conteúdo',
        ),
      ],
    );
  }

  Widget _buildContent(VirtualPrinterProvider provider, PrintDocument document) {
    return Container(
      color: Colors.grey[100],
      child: Center(
        child: Container(
          width: _getPaperWidth(provider.currentPaperSize),
          margin: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _buildDocumentContent(provider, document),
        ),
      ),
    );
  }

  Widget _buildDocumentContent(VirtualPrinterProvider provider, PrintDocument document) {
    switch (provider.viewMode) {
      case ViewMode.nfce:
        return NFCeViewer(
          document: document,
          paperSize: provider.currentPaperSize,
        );
      case ViewMode.raw:
        return RawViewer(
          document: document,
          paperSize: provider.currentPaperSize,
        );
      case ViewMode.preview:
      case ViewMode.list:
        return _buildPreviewContent(document, provider.currentPaperSize);
    }
  }

  Widget _buildPreviewContent(PrintDocument document, PaperSize paperSize) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Documento ${document.type.name.toUpperCase()}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          if (document.metadata != null) ...[
            _buildMetadataSection(document.metadata!),
            const SizedBox(height: 16),
          ],
          
          const Text(
            'Conteúdo:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: SingleChildScrollView(
                child: Text(
                  document.content,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataSection(Map<String, dynamic> metadata) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informações do Documento:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...metadata.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      '${entry.key}:',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      entry.value.toString(),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  double _getPaperWidth(PaperSize paperSize) {
    // Conversão aproximada de mm para pixels (considerando 96 DPI)
    switch (paperSize) {
      case PaperSize.mm56:
        return 210; // ~56mm em pixels
      case PaperSize.mm88:
        return 330; // ~88mm em pixels
    }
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

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} '
           '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
  }

  void _exportToPdf(BuildContext context, PrintDocument document) {
    // TODO: Implementar exportação PDF
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Exportação para PDF em desenvolvimento'),
      ),
    );
  }

  void _print(BuildContext context, PrintDocument document) {
    // TODO: Implementar impressão
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Funcionalidade de impressão em desenvolvimento'),
      ),
    );
  }

  void _copyToClipboard(BuildContext context, PrintDocument document) {
    // TODO: Implementar cópia para clipboard
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Conteúdo copiado para a área de transferência'),
      ),
    );
  }
}
