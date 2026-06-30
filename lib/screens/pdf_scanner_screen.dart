import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfScannerScreen extends StatefulWidget {
  const PdfScannerScreen({super.key});

  @override
  State<PdfScannerScreen> createState() => _PdfScannerScreenState();
}

class _PdfScannerScreenState extends State<PdfScannerScreen> {
  final MobileScannerController _controller =
      MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);

  bool _pdfVisible = false;
  bool _mostrandoError = false; // evita que el SnackBar se repita en cada frame

  void _onDetect(BarcodeCapture capture) {
    if (_pdfVisible || _mostrandoError) return;

    final String? raw = capture.barcodes.first.rawValue?.trim().toLowerCase();
    if (raw == null || raw.isEmpty) return;

    // LÓGICA: Solo "bryam" es válido, cualquier otra cosa es error
    if (raw.contains('bryam')) {
      setState(() => _pdfVisible = true);
      _controller.stop();
    } else {
      _mostrarErrorQrInvalido();
    }
  }

  void _mostrarErrorQrInvalido() {
    _mostrandoError = true;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('QR no válido. Escanea el código de la hoja de vida de Bryam.'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );

    // Después de 2 segundos volvemos a permitir detecciones
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _mostrandoError = false);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PDF de Bryam')),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          if (_pdfVisible) SfPdfViewer.asset('assets/pdfs/bryam.pdf'),
        ],
      ),
    );
  }
}