import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:logger/logger.dart';
import '../models/print_document.dart';
import '../models/printer_config.dart';

class NetworkPrinterServer {
  ServerSocket? _server;
  final Logger _logger = Logger();
  final PrinterConfig config;
  final Function(PrintDocument) onDocumentReceived;
  bool _isRunning = false;

  NetworkPrinterServer({
    required this.config,
    required this.onDocumentReceived,
  });

  bool get isRunning => _isRunning;

  Future<void> start() async {
    if (_isRunning) {
      _logger.w('Servidor já está rodando');
      return;
    }

    try {
      _server = await ServerSocket.bind(config.ip, config.port);
      _isRunning = true;
      
      _logger.i('Servidor iniciado em ${config.ip}:${config.port}');
      
      _server!.listen((Socket client) {
        _handleClient(client);
      });
      
    } catch (e) {
      _logger.e('Erro ao iniciar servidor: $e');
      _isRunning = false;
      rethrow;
    }
  }

  Future<void> stop() async {
    if (!_isRunning) return;
    
    try {
      await _server?.close();
      _server = null;
      _isRunning = false;
      _logger.i('Servidor parado');
    } catch (e) {
      _logger.e('Erro ao parar servidor: $e');
    }
  }

  void _handleClient(Socket client) {
    _logger.i('Cliente conectado: ${client.remoteAddress.address}:${client.remotePort}');
    
    final List<int> buffer = [];
    
    client.listen(
      (Uint8List data) {
        buffer.addAll(data);
      },
      onDone: () {
        _processReceivedData(buffer, client);
        client.close();
        _logger.i('Cliente desconectado: ${client.remoteAddress.address}:${client.remotePort}');
      },
      onError: (error) {
        _logger.e('Erro na conexão com cliente: $error');
        client.close();
      },
    );
  }

  void _processReceivedData(List<int> data, Socket client) {
    if (data.isEmpty) return;
    
    try {
      // Tenta decodificar como UTF-8 primeiro
      String content = utf8.decode(data, allowMalformed: true);
      DocumentType type = _detectDocumentType(content, data);
      
      final document = PrintDocument(
        type: type,
        content: content,
        metadata: {
          'rawData': data,
          'size': data.length,
          'encoding': 'utf-8',
        },
        sourceIP: client.remoteAddress.address,
        sourcePort: client.remotePort,
      );
      
      _logger.i('Documento recebido: ${type.name}, tamanho: ${data.length} bytes');
      onDocumentReceived(document);
      
      // Envia confirmação de recebimento
      client.add(utf8.encode('OK\n'));
      
    } catch (e) {
      _logger.e('Erro ao processar dados recebidos: $e');
      client.add(utf8.encode('ERROR: $e\n'));
    }
  }

  DocumentType _detectDocumentType(String content, List<int> rawData) {
    // Remove caracteres de controle comuns em impressoras ESC/POS
    final cleanContent = content
        .replaceAll(RegExp(r'[\x00-\x1F\x7F-\x9F]'), '')
        .trim();
    
    // Verifica se é XML
    if (cleanContent.contains('<?xml') || 
        cleanContent.contains('<NFe') || 
        cleanContent.contains('<nfeProc') ||
        cleanContent.contains('<infNFe')) {
      
      if (cleanContent.contains('<NFe') && cleanContent.contains('mod="65"')) {
        return DocumentType.nfce;
      } else if (cleanContent.contains('<NFe') && cleanContent.contains('mod="55"')) {
        return DocumentType.nfe;
      }
      return DocumentType.xml;
    }
    
    // Verifica se contém comandos ESC/POS
    if (rawData.any((byte) => byte == 0x1B)) {
      return DocumentType.cupom;
    }
    
    // Verifica se é DANFE baseado no conteúdo
    if (cleanContent.contains('DANFE') || 
        cleanContent.contains('Documento Auxiliar') ||
        cleanContent.contains('Nota Fiscal')) {
      return DocumentType.danfe;
    }
    
    return DocumentType.raw;
  }

  Future<void> restart() async {
    await stop();
    await Future.delayed(const Duration(milliseconds: 500));
    await start();
  }
}
