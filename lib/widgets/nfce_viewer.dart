import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/print_document.dart';
import '../services/document_parser.dart';

class NFCeViewer extends StatelessWidget {
  final PrintDocument document;
  final PaperSize paperSize;

  const NFCeViewer({
    super.key,
    required this.document,
    required this.paperSize,
  });

  @override
  Widget build(BuildContext context) {
    final parser = DocumentParser();
    final parsed = parser.parseNFCeXml(document.content);

    if (parsed == null) {
      return _buildErrorState();
    }

    return Container(
      padding: EdgeInsets.all(paperSize == PaperSize.mm56 ? 8.0 : 12.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(parsed),
            _buildSeparator(),
            _buildEmitente(parsed),
            _buildSeparator(),
            _buildDocumentInfo(parsed),
            _buildSeparator(),
            _buildItens(parsed),
            _buildSeparator(),
            _buildTotal(parsed),
            if (parsed.qrCode != null) ...[
              _buildSeparator(),
              _buildQRCode(parsed),
            ],
            if (parsed.protocolo != null) ...[
              _buildSeparator(),
              _buildProtocolo(parsed),
            ],
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red,
            ),
            SizedBox(height: 16),
            Text(
              'Erro ao processar NFCe',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'O XML não pôde ser processado corretamente',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ParsedNFCe nfce) {
    return Column(
      children: [
        Text(
          'CUPOM FISCAL ELETRÔNICO - SAT',
          style: TextStyle(
            fontSize: _getFontSize(12),
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          'NFC-e',
          style: TextStyle(
            fontSize: _getFontSize(10),
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          'Não é documento fiscal',
          style: TextStyle(
            fontSize: _getFontSize(8),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildEmitente(ParsedNFCe nfce) {
    final parser = DocumentParser();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          nfce.nomeFantasiaEmitente,
          style: TextStyle(
            fontSize: _getFontSize(10),
            fontWeight: FontWeight.bold,
          ),
        ),
        if (nfce.nomeFantasiaEmitente != nfce.razaoSocialEmitente)
          Text(
            nfce.razaoSocialEmitente,
            style: TextStyle(fontSize: _getFontSize(8)),
          ),
        Text(
          'CNPJ: ${parser.formatCnpj(nfce.cnpjEmitente)}',
          style: TextStyle(fontSize: _getFontSize(8)),
        ),
      ],
    );
  }

  Widget _buildDocumentInfo(ParsedNFCe nfce) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'NFC-e nº ${nfce.numeroNota} Série ${nfce.serie}',
          style: TextStyle(
            fontSize: _getFontSize(8),
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'Emissão: ${dateFormat.format(nfce.dataEmissao)}',
          style: TextStyle(fontSize: _getFontSize(8)),
        ),
        Text(
          'Chave de Acesso:',
          style: TextStyle(fontSize: _getFontSize(8)),
        ),
        Text(
          _formatChaveAcesso(nfce.chaveAcesso),
          style: TextStyle(
            fontSize: _getFontSize(7),
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  Widget _buildItens(ParsedNFCe nfce) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ITENS',
          style: TextStyle(
            fontSize: _getFontSize(8),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        ...nfce.itens.asMap().entries.map((entry) {
          final index = entry.key + 1;
          final item = entry.value;
          return _buildItem(index, item);
        }).toList(),
      ],
    );
  }

  Widget _buildItem(int index, ItemNFCe item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$index. ${item.descricao}',
            style: TextStyle(
              fontSize: _getFontSize(8),
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Cód: ${item.codigo}',
                style: TextStyle(fontSize: _getFontSize(7)),
              ),
              Text(
                item.unidade,
                style: TextStyle(fontSize: _getFontSize(7)),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${item.quantidade.toStringAsFixed(3)} x ${_formatCurrency(item.valorUnitario)}',
                style: TextStyle(fontSize: _getFontSize(7)),
              ),
              Text(
                _formatCurrency(item.valorTotal),
                style: TextStyle(
                  fontSize: _getFontSize(8),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotal(ParsedNFCe nfce) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'TOTAL R\$',
              style: TextStyle(
                fontSize: _getFontSize(12),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              _formatCurrency(nfce.valorTotal),
              style: TextStyle(
                fontSize: _getFontSize(12),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQRCode(ParsedNFCe nfce) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Center(
            child: Text(
              'QR CODE',
              style: TextStyle(fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Consulte pela chave de acesso em:',
          style: TextStyle(fontSize: _getFontSize(6)),
          textAlign: TextAlign.center,
        ),
        Text(
          'www.sefaz.rs.gov.br/nfce',
          style: TextStyle(fontSize: _getFontSize(6)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildProtocolo(ParsedNFCe nfce) {
    return Text(
      'Protocolo de autorização: ${nfce.protocolo}',
      style: TextStyle(fontSize: _getFontSize(7)),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildFooter() {
    final now = DateTime.now();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');
    
    return Column(
      children: [
        Text(
          'Documento impresso virtualmente',
          style: TextStyle(
            fontSize: _getFontSize(6),
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          'em ${dateFormat.format(now)}',
          style: TextStyle(
            fontSize: _getFontSize(6),
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSeparator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        height: 1,
        color: Colors.black,
      ),
    );
  }

  double _getFontSize(double baseSize) {
    // Ajusta o tamanho da fonte baseado no tamanho da bobina
    final factor = paperSize == PaperSize.mm56 ? 0.8 : 1.0;
    return baseSize * factor;
  }

  String _formatCurrency(double value) {
    return 'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  String _formatChaveAcesso(String chave) {
    if (chave.length != 44) return chave;
    
    final formatted = StringBuffer();
    for (int i = 0; i < chave.length; i += 4) {
      if (i > 0) formatted.write(' ');
      final end = (i + 4).clamp(0, chave.length);
      formatted.write(chave.substring(i, end));
    }
    return formatted.toString();
  }
}
