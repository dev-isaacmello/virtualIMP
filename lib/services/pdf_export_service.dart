import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:logger/logger.dart';
import '../models/print_document.dart';
import '../services/document_parser.dart';

class PdfExportService {
  final Logger _logger = Logger();

  Future<File> exportToPdf(
    PrintDocument document,
    PaperSize paperSize, {
    String? customFileName,
  }) async {
    try {
      final pdf = pw.Document();
      
      // Define o formato da página baseado no tamanho da bobina
      final pageFormat = _getPageFormat(paperSize);
      
      // Cria o conteúdo do PDF baseado no tipo do documento
      final content = await _buildPdfContent(document, paperSize);
      
      pdf.addPage(
        pw.Page(
          pageFormat: pageFormat,
          margin: const pw.EdgeInsets.all(8),
          build: (pw.Context context) => content,
        ),
      );

      // Salva o arquivo
      final fileName = customFileName ?? _generateFileName(document);
      final file = await _savePdfFile(pdf, fileName);
      
      _logger.i('PDF exportado: ${file.path}');
      return file;
      
    } catch (e) {
      _logger.e('Erro ao exportar PDF: $e');
      rethrow;
    }
  }

  Future<void> printDocument(
    PrintDocument document,
    PaperSize paperSize,
  ) async {
    try {
      final pdf = pw.Document();
      final pageFormat = _getPageFormat(paperSize);
      final content = await _buildPdfContent(document, paperSize);
      
      pdf.addPage(
        pw.Page(
          pageFormat: pageFormat,
          margin: const pw.EdgeInsets.all(8),
          build: (pw.Context context) => content,
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: _generateFileName(document),
      );
      
    } catch (e) {
      _logger.e('Erro ao imprimir documento: $e');
      rethrow;
    }
  }

  PdfPageFormat _getPageFormat(PaperSize paperSize) {
    switch (paperSize) {
      case PaperSize.mm56:
        // 56mm de largura, altura variável
        return PdfPageFormat(
          56 * PdfPageFormat.mm,
          200 * PdfPageFormat.mm, // Altura inicial, será ajustada automaticamente
          marginAll: 2 * PdfPageFormat.mm,
        );
      case PaperSize.mm88:
        // 88mm de largura, altura variável  
        return PdfPageFormat(
          88 * PdfPageFormat.mm,
          200 * PdfPageFormat.mm,
          marginAll: 3 * PdfPageFormat.mm,
        );
    }
  }

  Future<pw.Widget> _buildPdfContent(
    PrintDocument document,
    PaperSize paperSize,
  ) async {
    switch (document.type) {
      case DocumentType.nfce:
      case DocumentType.nfe:
        return _buildNFCePdf(document, paperSize);
      case DocumentType.raw:
      case DocumentType.cupom:
        return _buildRawPdf(document, paperSize);
      default:
        return _buildGenericPdf(document, paperSize);
    }
  }

  Future<pw.Widget> _buildNFCePdf(
    PrintDocument document,
    PaperSize paperSize,
  ) async {
    final parser = DocumentParser();
    final parsed = parser.parseNFCeXml(document.content);
    
    if (parsed == null) {
      return _buildErrorPdf('Erro ao processar NFCe');
    }

    final fontSize = paperSize == PaperSize.mm56 ? 6.0 : 8.0;
    final titleFontSize = paperSize == PaperSize.mm56 ? 8.0 : 10.0;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Cabeçalho
        pw.Center(
          child: pw.Column(
            children: [
              pw.Text(
                'CUPOM FISCAL ELETRÔNICO - SAT',
                style: pw.TextStyle(
                  fontSize: titleFontSize,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
              pw.Text(
                'NFC-e',
                style: pw.TextStyle(
                  fontSize: fontSize + 1,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'Não é documento fiscal',
                style: pw.TextStyle(fontSize: fontSize - 1),
              ),
            ],
          ),
        ),
        
        pw.SizedBox(height: 8),
        pw.Divider(),
        
        // Emitente
        pw.Text(
          parsed.nomeFantasiaEmitente,
          style: pw.TextStyle(
            fontSize: fontSize + 1,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        if (parsed.nomeFantasiaEmitente != parsed.razaoSocialEmitente)
          pw.Text(parsed.razaoSocialEmitente, style: pw.TextStyle(fontSize: fontSize)),
        pw.Text(
          'CNPJ: ${parser.formatCnpj(parsed.cnpjEmitente)}',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        
        pw.SizedBox(height: 8),
        pw.Divider(),
        
        // Informações do documento
        pw.Text(
          'NFC-e nº ${parsed.numeroNota} Série ${parsed.serie}',
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Text(
          'Emissão: ${_formatDateTime(parsed.dataEmissao)}',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text(
          'Chave de Acesso:',
          style: pw.TextStyle(fontSize: fontSize),
        ),
        pw.Text(
          parser.formatChaveAcesso(parsed.chaveAcesso),
          style: pw.TextStyle(
            fontSize: fontSize - 1,
          ),
        ),
        
        pw.SizedBox(height: 8),
        pw.Divider(),
        
        // Itens
        pw.Text(
          'ITENS',
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 4),
        
        ...parsed.itens.asMap().entries.map((entry) {
          final index = entry.key + 1;
          final item = entry.value;
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 6),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '$index. ${item.descricao}',
                  style: pw.TextStyle(
                    fontSize: fontSize,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Cód: ${item.codigo}',
                      style: pw.TextStyle(fontSize: fontSize - 1),
                    ),
                    pw.Text(
                      item.unidade,
                      style: pw.TextStyle(fontSize: fontSize - 1),
                    ),
                  ],
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      '${item.quantidade.toStringAsFixed(3)} x ${parser.formatCurrency(item.valorUnitario)}',
                      style: pw.TextStyle(fontSize: fontSize - 1),
                    ),
                    pw.Text(
                      parser.formatCurrency(item.valorTotal),
                      style: pw.TextStyle(
                        fontSize: fontSize,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
        
        pw.SizedBox(height: 8),
        pw.Divider(),
        
        // Total
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'TOTAL R\$',
              style: pw.TextStyle(
                fontSize: titleFontSize,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              parser.formatCurrency(parsed.valorTotal),
              style: pw.TextStyle(
                fontSize: titleFontSize,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
        
        pw.SizedBox(height: 8),
        pw.Divider(),
        
        // QR Code placeholder
        if (parsed.qrCode != null) ...[
          pw.Center(
            child: pw.Column(
              children: [
                pw.Container(
                  width: 60,
                  height: 60,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(),
                  ),
                  child: pw.Center(
                    child: pw.Text(
                      'QR CODE',
                      style: pw.TextStyle(fontSize: fontSize - 2),
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Consulte pela chave de acesso em:',
                  style: pw.TextStyle(fontSize: fontSize - 2),
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  'www.sefaz.rs.gov.br/nfce',
                  style: pw.TextStyle(fontSize: fontSize - 2),
                  textAlign: pw.TextAlign.center,
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Divider(),
        ],
        
        // Protocolo
        if (parsed.protocolo != null) ...[
          pw.Center(
            child: pw.Text(
              'Protocolo de autorização: ${parsed.protocolo}',
              style: pw.TextStyle(fontSize: fontSize - 1),
              textAlign: pw.TextAlign.center,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Divider(),
        ],
        
        // Footer
        pw.Center(
          child: pw.Column(
            children: [
              pw.Text(
                'Documento impresso virtualmente',
                style: pw.TextStyle(
                  fontSize: fontSize - 2,
                  fontStyle: pw.FontStyle.italic,
                ),
                textAlign: pw.TextAlign.center,
              ),
              pw.Text(
                'em ${_formatDateTime(DateTime.now())}',
                style: pw.TextStyle(
                  fontSize: fontSize - 2,
                  fontStyle: pw.FontStyle.italic,
                ),
                textAlign: pw.TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _buildRawPdf(PrintDocument document, PaperSize paperSize) {
    final fontSize = paperSize == PaperSize.mm56 ? 6.0 : 8.0;
    final lines = document.content.split('\n');
    
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Documento ${document.type.name.toUpperCase()}',
          style: pw.TextStyle(
            fontSize: fontSize + 2,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Divider(),
        
        ...lines.map((line) {
          // Remove caracteres de controle
          final cleanLine = line.replaceAll(RegExp(r'[\x00-\x1F\x7F-\x9F]'), '');
          return pw.Text(
            cleanLine.isEmpty ? ' ' : cleanLine,
            style: pw.TextStyle(
              fontSize: fontSize,
            ),
          );
        }).toList(),
        
        pw.SizedBox(height: 16),
        pw.Divider(),
        pw.Center(
          child: pw.Text(
            'Impressão virtual - ${_formatDateTime(DateTime.now())}',
            style: pw.TextStyle(
              fontSize: fontSize - 1,
              fontStyle: pw.FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildGenericPdf(PrintDocument document, PaperSize paperSize) {
    final fontSize = paperSize == PaperSize.mm56 ? 6.0 : 8.0;
    
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Documento ${document.type.name.toUpperCase()}',
          style: pw.TextStyle(
            fontSize: fontSize + 2,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Divider(),
        
        if (document.metadata != null) ...[
          pw.Text(
            'Informações:',
            style: pw.TextStyle(
              fontSize: fontSize + 1,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          ...document.metadata!.entries.map((entry) {
            return pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 2),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Container(
                    width: 80,
                    child: pw.Text(
                      '${entry.key}:',
                      style: pw.TextStyle(
                        fontSize: fontSize,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      entry.value.toString(),
                      style: pw.TextStyle(fontSize: fontSize),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          pw.SizedBox(height: 8),
          pw.Divider(),
        ],
        
        pw.Text(
          'Conteúdo:',
          style: pw.TextStyle(
            fontSize: fontSize + 1,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          document.content,
          style: pw.TextStyle(
            fontSize: fontSize,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildErrorPdf(String message) {
    return pw.Center(
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Text(
            'Erro',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(message),
        ],
      ),
    );
  }

  String _generateFileName(PrintDocument document) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final type = document.type.name.toUpperCase();
    
    if (document.metadata != null) {
      final metadata = document.metadata!;
      if (metadata.containsKey('numeroNota') && metadata.containsKey('serie')) {
        return '${type}_${metadata['serie']}_${metadata['numeroNota']}_$timestamp.pdf';
      }
    }
    
    return '${type}_${document.id.substring(0, 8)}_$timestamp.pdf';
  }

  Future<File> _savePdfFile(pw.Document pdf, String fileName) async {
    final directory = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} '
           '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
  }
}
