import 'package:xml/xml.dart';
import 'package:logger/logger.dart';
import '../models/print_document.dart';

class ParsedNFCe {
  final String chaveAcesso;
  final String numeroNota;
  final String serie;
  final String razaoSocialEmitente;
  final String cnpjEmitente;
  final String nomeFantasiaEmitente;
  final DateTime dataEmissao;
  final double valorTotal;
  final List<ItemNFCe> itens;
  final String? qrCode;
  final String? protocolo;
  final String? xmlCompleto;

  ParsedNFCe({
    required this.chaveAcesso,
    required this.numeroNota,
    required this.serie,
    required this.razaoSocialEmitente,
    required this.cnpjEmitente,
    required this.nomeFantasiaEmitente,
    required this.dataEmissao,
    required this.valorTotal,
    required this.itens,
    this.qrCode,
    this.protocolo,
    this.xmlCompleto,
  });
}

class ItemNFCe {
  final String codigo;
  final String descricao;
  final double quantidade;
  final String unidade;
  final double valorUnitario;
  final double valorTotal;

  ItemNFCe({
    required this.codigo,
    required this.descricao,
    required this.quantidade,
    required this.unidade,
    required this.valorUnitario,
    required this.valorTotal,
  });
}

class DocumentParser {
  final Logger _logger = Logger();

  ParsedNFCe? parseNFCeXml(String xmlContent) {
    try {
      final document = XmlDocument.parse(xmlContent);
      
      // Procura pelo elemento NFe dentro de nfeProc ou diretamente
      XmlElement? nfeElement = document.findAllElements('NFe').firstOrNull;
      
      if (nfeElement == null) {
        // Tenta encontrar dentro de nfeProc
        final nfeProcElement = document.findAllElements('nfeProc').firstOrNull;
        if (nfeProcElement != null) {
          nfeElement = nfeProcElement.findElements('NFe').firstOrNull;
        }
      }
      
      if (nfeElement == null) {
        _logger.w('Elemento NFe não encontrado no XML');
        return null;
      }

      final infNFe = nfeElement.findElements('infNFe').firstOrNull;
      if (infNFe == null) {
        _logger.w('Elemento infNFe não encontrado');
        return null;
      }

      // Extrai informações básicas
      final ide = infNFe.findElements('ide').firstOrNull;
      final emit = infNFe.findElements('emit').firstOrNull;
      final total = infNFe.findElements('total').firstOrNull;
      
      if (ide == null || emit == null || total == null) {
        _logger.w('Elementos obrigatórios não encontrados no XML');
        return null;
      }

      // Chave de acesso
      final chaveAcesso = infNFe.getAttribute('Id')?.replaceAll('NFe', '') ?? '';
      
      // Informações da nota
      final numeroNota = ide.findElements('nNF').firstOrNull?.innerText ?? '';
      final serie = ide.findElements('serie').firstOrNull?.innerText ?? '';
      final dataEmissaoStr = ide.findElements('dhEmi').firstOrNull?.innerText ?? 
                            ide.findElements('dEmi').firstOrNull?.innerText ?? '';
      
      DateTime dataEmissao;
      try {
        dataEmissao = DateTime.parse(dataEmissaoStr);
      } catch (e) {
        dataEmissao = DateTime.now();
      }

      // Informações do emitente
      final razaoSocial = emit.findElements('xNome').firstOrNull?.innerText ?? '';
      final cnpj = emit.findElements('CNPJ').firstOrNull?.innerText ?? '';
      final nomeFantasia = emit.findElements('xFant').firstOrNull?.innerText ?? razaoSocial;

      // Valor total
      final icmsTot = total.findElements('ICMSTot').firstOrNull;
      final valorTotalStr = icmsTot?.findElements('vNF').firstOrNull?.innerText ?? '0';
      final valorTotal = double.tryParse(valorTotalStr) ?? 0.0;

      // Itens da nota
      final itens = <ItemNFCe>[];
      for (final det in infNFe.findElements('det')) {
        final prod = det.findElements('prod').firstOrNull;
        if (prod != null) {
          final item = ItemNFCe(
            codigo: prod.findElements('cProd').firstOrNull?.innerText ?? '',
            descricao: prod.findElements('xProd').firstOrNull?.innerText ?? '',
            quantidade: double.tryParse(prod.findElements('qCom').firstOrNull?.innerText ?? '1') ?? 1.0,
            unidade: prod.findElements('uCom').firstOrNull?.innerText ?? 'UN',
            valorUnitario: double.tryParse(prod.findElements('vUnCom').firstOrNull?.innerText ?? '0') ?? 0.0,
            valorTotal: double.tryParse(prod.findElements('vProd').firstOrNull?.innerText ?? '0') ?? 0.0,
          );
          itens.add(item);
        }
      }

      // QR Code (se presente)
      final infNFeSupl = infNFe.findElements('infNFeSupl').firstOrNull;
      final qrCode = infNFeSupl?.findElements('qrCode').firstOrNull?.innerText;

      // Protocolo (se presente)
      String? protocolo;
      final protNFe = document.findAllElements('protNFe').firstOrNull;
      if (protNFe != null) {
        final infProt = protNFe.findElements('infProt').firstOrNull;
        protocolo = infProt?.findElements('nProt').firstOrNull?.innerText;
      }

      return ParsedNFCe(
        chaveAcesso: chaveAcesso,
        numeroNota: numeroNota,
        serie: serie,
        razaoSocialEmitente: razaoSocial,
        cnpjEmitente: cnpj,
        nomeFantasiaEmitente: nomeFantasia,
        dataEmissao: dataEmissao,
        valorTotal: valorTotal,
        itens: itens,
        qrCode: qrCode,
        protocolo: protocolo,
        xmlCompleto: xmlContent,
      );

    } catch (e) {
      _logger.e('Erro ao fazer parse do XML NFCe: $e');
      return null;
    }
  }

  String formatCurrency(double value) {
    return 'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  String formatCnpj(String cnpj) {
    if (cnpj.length != 14) return cnpj;
    return '${cnpj.substring(0, 2)}.${cnpj.substring(2, 5)}.${cnpj.substring(5, 8)}/${cnpj.substring(8, 12)}-${cnpj.substring(12)}';
  }

  String formatChaveAcesso(String chave) {
    if (chave.length != 44) return chave;
    final formatted = StringBuffer();
    for (int i = 0; i < chave.length; i += 4) {
      if (i > 0) formatted.write(' ');
      formatted.write(chave.substring(i, (i + 4).clamp(0, chave.length)));
    }
    return formatted.toString();
  }

  Map<String, dynamic> extractMetadata(PrintDocument document) {
    final metadata = <String, dynamic>{};
    
    switch (document.type) {
      case DocumentType.nfce:
      case DocumentType.nfe:
      case DocumentType.xml:
        final parsed = parseNFCeXml(document.content);
        if (parsed != null) {
          metadata.addAll({
            'chaveAcesso': parsed.chaveAcesso,
            'numeroNota': parsed.numeroNota,
            'serie': parsed.serie,
            'razaoSocial': parsed.razaoSocialEmitente,
            'cnpj': parsed.cnpjEmitente,
            'dataEmissao': parsed.dataEmissao.toIso8601String(),
            'valorTotal': parsed.valorTotal,
            'quantidadeItens': parsed.itens.length,
          });
        }
        break;
      default:
        metadata['contentPreview'] = document.content.length > 100 
            ? '${document.content.substring(0, 100)}...'
            : document.content;
        break;
    }
    
    return metadata;
  }
}
