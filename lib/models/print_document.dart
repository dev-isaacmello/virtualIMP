import 'package:uuid/uuid.dart';

enum DocumentType {
  nfce,
  nfe,
  cupom,
  danfe,
  raw,
  xml,
}

enum PaperSize {
  mm56(56, "56mm"),
  mm88(88, "88mm");

  const PaperSize(this.width, this.displayName);
  final int width;
  final String displayName;
}

class PrintDocument {
  final String id;
  final DocumentType type;
  final String content;
  final Map<String, dynamic>? metadata;
  final DateTime receivedAt;
  final String sourceIP;
  final int sourcePort;
  
  PrintDocument({
    String? id,
    required this.type,
    required this.content,
    this.metadata,
    DateTime? receivedAt,
    required this.sourceIP,
    required this.sourcePort,
  }) : 
    id = id ?? const Uuid().v4(),
    receivedAt = receivedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'content': content,
    'metadata': metadata,
    'receivedAt': receivedAt.toIso8601String(),
    'sourceIP': sourceIP,
    'sourcePort': sourcePort,
  };

  factory PrintDocument.fromJson(Map<String, dynamic> json) => PrintDocument(
    id: json['id'],
    type: DocumentType.values.firstWhere((e) => e.name == json['type']),
    content: json['content'],
    metadata: json['metadata'],
    receivedAt: DateTime.parse(json['receivedAt']),
    sourceIP: json['sourceIP'],
    sourcePort: json['sourcePort'],
  );

  PrintDocument copyWith({
    String? id,
    DocumentType? type,
    String? content,
    Map<String, dynamic>? metadata,
    DateTime? receivedAt,
    String? sourceIP,
    int? sourcePort,
  }) => PrintDocument(
    id: id ?? this.id,
    type: type ?? this.type,
    content: content ?? this.content,
    metadata: metadata ?? this.metadata,
    receivedAt: receivedAt ?? this.receivedAt,
    sourceIP: sourceIP ?? this.sourceIP,
    sourcePort: sourcePort ?? this.sourcePort,
  );
}
