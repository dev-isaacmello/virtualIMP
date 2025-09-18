import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import '../models/print_document.dart';
import '../models/printer_config.dart';
import 'network_printer_server.dart';
import 'document_parser.dart';

enum ViewMode {
  list,
  preview,
  nfce,
  raw,
}

class VirtualPrinterProvider extends ChangeNotifier {
  final Logger _logger = Logger();
  final DocumentParser _parser = DocumentParser();
  
  NetworkPrinterServer? _server;
  PrinterConfig _config = PrinterConfig.defaultConfig;
  final List<PrintDocument> _documents = [];
  PrintDocument? _selectedDocument;
  ViewMode _viewMode = ViewMode.list;
  PaperSize _currentPaperSize = PaperSize.mm88;
  bool _isServerRunning = false;

  // Getters
  PrinterConfig get config => _config;
  List<PrintDocument> get documents => List.unmodifiable(_documents);
  PrintDocument? get selectedDocument => _selectedDocument;
  ViewMode get viewMode => _viewMode;
  PaperSize get currentPaperSize => _currentPaperSize;
  bool get isServerRunning => _isServerRunning;
  int get documentCount => _documents.length;

  // Server management
  Future<void> startServer() async {
    if (_server != null && _server!.isRunning) {
      _logger.w('Servidor já está rodando');
      return;
    }

    try {
      _server = NetworkPrinterServer(
        config: _config,
        onDocumentReceived: _onDocumentReceived,
      );
      
      await _server!.start();
      _isServerRunning = true;
      _logger.i('Servidor iniciado com sucesso');
      notifyListeners();
    } catch (e) {
      _logger.e('Erro ao iniciar servidor: $e');
      _isServerRunning = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> stopServer() async {
    if (_server == null) return;

    try {
      await _server!.stop();
      _isServerRunning = false;
      _logger.i('Servidor parado');
      notifyListeners();
    } catch (e) {
      _logger.e('Erro ao parar servidor: $e');
    }
  }

  Future<void> restartServer() async {
    await stopServer();
    await Future.delayed(const Duration(milliseconds: 500));
    await startServer();
  }

  // Configuration management
  Future<void> updateConfig(PrinterConfig newConfig) async {
    final wasRunning = _isServerRunning;
    
    if (wasRunning) {
      await stopServer();
    }
    
    _config = newConfig;
    _currentPaperSize = newConfig.defaultPaperSize;
    
    if (wasRunning && newConfig.isActive) {
      await startServer();
    }
    
    notifyListeners();
  }

  // Document management
  void _onDocumentReceived(PrintDocument document) {
    // Adiciona metadata extraída
    final metadata = _parser.extractMetadata(document);
    final updatedDocument = document.copyWith(
      metadata: {...?document.metadata, ...metadata},
    );
    
    _documents.insert(0, updatedDocument); // Adiciona no início da lista
    
    // Limita o número de documentos armazenados
    if (_documents.length > 1000) {
      _documents.removeRange(1000, _documents.length);
    }
    
    _logger.i('Novo documento recebido: ${document.type.name}');
    notifyListeners();
  }

  void selectDocument(PrintDocument? document) {
    _selectedDocument = document;
    if (document != null) {
      _viewMode = _getPreferredViewMode(document);
    }
    notifyListeners();
  }

  void clearDocuments() {
    _documents.clear();
    _selectedDocument = null;
    _viewMode = ViewMode.list;
    notifyListeners();
  }

  void removeDocument(PrintDocument document) {
    _documents.remove(document);
    if (_selectedDocument?.id == document.id) {
      _selectedDocument = null;
      _viewMode = ViewMode.list;
    }
    notifyListeners();
  }

  // View management
  void setViewMode(ViewMode mode) {
    _viewMode = mode;
    notifyListeners();
  }

  void setPaperSize(PaperSize size) {
    _currentPaperSize = size;
    notifyListeners();
  }

  ViewMode _getPreferredViewMode(PrintDocument document) {
    switch (document.type) {
      case DocumentType.nfce:
      case DocumentType.nfe:
        return ViewMode.nfce;
      case DocumentType.raw:
      case DocumentType.cupom:
        return ViewMode.raw;
      default:
        return ViewMode.preview;
    }
  }

  // Utility methods
  List<PrintDocument> getDocumentsByType(DocumentType type) {
    return _documents.where((doc) => doc.type == type).toList();
  }

  List<PrintDocument> getRecentDocuments({int limit = 10}) {
    return _documents.take(limit).toList();
  }

  Map<DocumentType, int> getDocumentStats() {
    final stats = <DocumentType, int>{};
    for (final doc in _documents) {
      stats[doc.type] = (stats[doc.type] ?? 0) + 1;
    }
    return stats;
  }

  @override
  void dispose() {
    _server?.stop();
    super.dispose();
  }
}
