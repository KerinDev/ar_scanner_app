import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class ScannerPDF extends StatefulWidget {
  const ScannerPDF({super.key});

  @override
  State<ScannerPDF> createState() => _ScannerPDFState();
}

class _ScannerPDFState extends State<ScannerPDF> {
  final MobileScannerController _controller = MobileScannerController();

  void _onDetect(BarcodeCapture capture) {
    final String? valor = capture.barcodes.first.rawValue?.trim().toLowerCase();
    
    if (valor == null) return;

    // 1. FILTRO DE SEGURIDAD
    if (valor.contains('zorro')) {
      _mostrarError("ERROR: Esto es un objeto 3D. Usa el otro botón.");
      return; 
    }

    // 2. LÓGICA DE APROBACIÓN
    if (valor.contains('bryam')) {
      _controller.stop(); // Detenemos antes de navegar
      
      // Navegamos a una pantalla nueva (La forma más segura)
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => VisorPdfPage(path: 'assets/pdfs/bryam.pdf'),
        ),
      );
    } else {
      _mostrarError("QR no reconocido como documento.");
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red.shade900),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lector de Documentos")),
      body: MobileScanner(controller: _controller, onDetect: _onDetect),
    );
  }
}

// --- PANTALLA NUEVA PARA EL PDF ---
class VisorPdfPage extends StatelessWidget {
  final String path;
  const VisorPdfPage({super.key, required this.path});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Documento")),
      body: SfPdfViewer.asset(path),
    );
  }
}