import 'print_document.dart';

class PrinterConfig {
  final String ip;
  final int port;
  final bool isActive;
  final String name;
  final PaperSize defaultPaperSize;
  
  const PrinterConfig({
    required this.ip,
    required this.port,
    required this.isActive,
    required this.name,
    required this.defaultPaperSize,
  });

  Map<String, dynamic> toJson() => {
    'ip': ip,
    'port': port,
    'isActive': isActive,
    'name': name,
    'defaultPaperSize': defaultPaperSize.name,
  };

  factory PrinterConfig.fromJson(Map<String, dynamic> json) => PrinterConfig(
    ip: json['ip'],
    port: json['port'],
    isActive: json['isActive'],
    name: json['name'],
    defaultPaperSize: PaperSize.values.firstWhere((e) => e.name == json['defaultPaperSize']),
  );

  PrinterConfig copyWith({
    String? ip,
    int? port,
    bool? isActive,
    String? name,
    PaperSize? defaultPaperSize,
  }) => PrinterConfig(
    ip: ip ?? this.ip,
    port: port ?? this.port,
    isActive: isActive ?? this.isActive,
    name: name ?? this.name,
    defaultPaperSize: defaultPaperSize ?? this.defaultPaperSize,
  );

  static const PrinterConfig defaultConfig = PrinterConfig(
    ip: '127.0.0.1',
    port: 9100,
    isActive: true,
    name: 'Impressora Virtual',
    defaultPaperSize: PaperSize.mm88,
  );
}
