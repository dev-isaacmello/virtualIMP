import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/virtual_printer_provider.dart';
import '../widgets/sidebar.dart';
import '../widgets/document_list.dart';
import '../widgets/document_viewer.dart';
import '../widgets/config_panel.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool _showConfig = false;

  @override
  void initState() {
    super.initState();
    // Inicia o servidor automaticamente
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VirtualPrinterProvider>().startServer();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 280,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: const Border(
                right: BorderSide(color: Colors.grey, width: 0.5),
              ),
            ),
            child: Sidebar(
              onConfigPressed: () {
                setState(() {
                  _showConfig = !_showConfig;
                });
              },
              showConfig: _showConfig,
            ),
          ),
          
          // Main content area
          Expanded(
            child: _showConfig 
                ? const ConfigPanel()
                : _buildMainContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Consumer<VirtualPrinterProvider>(
      builder: (context, provider, child) {
        if (provider.selectedDocument == null) {
          return const DocumentList();
        }

        return Row(
          children: [
            // Document list (collapsed)
            Container(
              width: 300,
              decoration: const BoxDecoration(
                border: Border(
                  right: BorderSide(color: Colors.grey, width: 0.5),
                ),
              ),
              child: const DocumentList(isCompact: true),
            ),
            
            // Document viewer
            const Expanded(
              child: DocumentViewer(),
            ),
          ],
        );
      },
    );
  }
}
