import 'package:flutter/material.dart';
import '../models/print_document.dart';

class RawViewer extends StatelessWidget {
  final PrintDocument document;
  final PaperSize paperSize;

  const RawViewer({
    super.key,
    required this.document,
    required this.paperSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(paperSize == PaperSize.mm56 ? 8.0 : 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          Expanded(
            child: _buildContent(),
          ),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getDocumentIcon(),
                size: 16,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 8),
              Text(
                'Documento ${document.type.name.toUpperCase()}',
                style: TextStyle(
                  fontSize: _getFontSize(12),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Tamanho: ${document.content.length} caracteres',
            style: TextStyle(
              fontSize: _getFontSize(10),
              color: Colors.grey[600],
            ),
          ),
          Text(
            'Origem: ${document.sourceIP}:${document.sourcePort}',
            style: TextStyle(
              fontSize: _getFontSize(10),
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final processedContent = _processContent(document.content);
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(4),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: processedContent.map((line) => _buildLine(line)).toList(),
        ),
      ),
    );
  }

  Widget _buildLine(ProcessedLine line) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Text(
        line.content,
        style: TextStyle(
          fontFamily: 'Courier New',
          fontSize: _getFontSize(line.fontSize),
          color: Colors.white,
          fontWeight: line.isBold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Container(
            height: 1,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 8),
          Text(
            'Visualização simulada de impressora térmica',
            style: TextStyle(
              fontSize: _getFontSize(8),
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            'Bobina: ${paperSize.displayName}',
            style: TextStyle(
              fontSize: _getFontSize(8),
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  List<ProcessedLine> _processContent(String content) {
    final lines = content.split('\n');
    final processedLines = <ProcessedLine>[];
    
    for (final line in lines) {
      processedLines.add(_processLine(line));
    }
    
    return processedLines;
  }

  ProcessedLine _processLine(String line) {
    // Remove caracteres de controle ESC/POS comuns
    String cleanLine = line;
    bool isBold = false;
    bool isLarge = false;
    bool isCentered = false;
    
    // Detecta comandos ESC/POS básicos
    if (line.contains('\x1B\x45\x01') || line.contains('\x1B\x47\x01')) {
      isBold = true;
      cleanLine = cleanLine.replaceAll('\x1B\x45\x01', '').replaceAll('\x1B\x47\x01', '');
    }
    
    if (line.contains('\x1B\x21\x10') || line.contains('\x1B\x21\x20')) {
      isLarge = true;
      cleanLine = cleanLine.replaceAll('\x1B\x21\x10', '').replaceAll('\x1B\x21\x20', '');
    }
    
    if (line.contains('\x1B\x61\x01')) {
      isCentered = true;
      cleanLine = cleanLine.replaceAll('\x1B\x61\x01', '');
    }
    
    // Remove outros caracteres de controle
    cleanLine = cleanLine.replaceAll(RegExp(r'[\x00-\x1F\x7F-\x9F]'), '');
    
    // Se a linha ficou vazia, mantém um espaço para preservar quebras de linha
    if (cleanLine.trim().isEmpty && line.isNotEmpty) {
      cleanLine = ' ';
    }
    
    // Centraliza o texto se necessário
    if (isCentered && cleanLine.trim().isNotEmpty) {
      final maxWidth = _getMaxLineWidth();
      final padding = ((maxWidth - cleanLine.length) / 2).round().clamp(0, maxWidth);
      cleanLine = ' ' * padding + cleanLine;
    }
    
    return ProcessedLine(
      content: cleanLine,
      isBold: isBold,
      fontSize: isLarge ? 12.0 : 10.0,
      isCentered: isCentered,
    );
  }

  int _getMaxLineWidth() {
    // Largura aproximada baseada no tamanho da bobina
    switch (paperSize) {
      case PaperSize.mm56:
        return 32; // ~32 caracteres
      case PaperSize.mm88:
        return 48; // ~48 caracteres
    }
  }

  double _getFontSize(double baseSize) {
    // Ajusta o tamanho da fonte baseado no tamanho da bobina
    final factor = paperSize == PaperSize.mm56 ? 0.8 : 1.0;
    return baseSize * factor;
  }

  IconData _getDocumentIcon() {
    switch (document.type) {
      case DocumentType.cupom:
        return Icons.receipt;
      case DocumentType.raw:
        return Icons.text_snippet;
      case DocumentType.danfe:
        return Icons.description;
      default:
        return Icons.document_scanner;
    }
  }
}

class ProcessedLine {
  final String content;
  final bool isBold;
  final double fontSize;
  final bool isCentered;

  ProcessedLine({
    required this.content,
    this.isBold = false,
    this.fontSize = 10.0,
    this.isCentered = false,
  });
}
