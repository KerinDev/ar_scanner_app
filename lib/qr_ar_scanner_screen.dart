import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

class QrArScannerScreen extends StatefulWidget {
  const QrArScannerScreen({super.key});

  @override
  State<QrArScannerScreen> createState() => _QrArScannerScreenState();
}

class _QrArScannerScreenState extends State<QrArScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);
  bool _modelVisible = false;

  void _onDetect(BarcodeCapture capture) {
    if (_modelVisible) return;
    final String? raw = capture.barcodes.first.rawValue;

    // LÓGICA ESTRICTA: Solo reacciona a "zorro"
    if (raw != null && raw.toLowerCase().contains('zorro')) {
      setState(() => _modelVisible = true);
      _controller.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Visor 3D')),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          
          // ETIQUETA DE AYUDA (Limpia, sin mencionar a nadie)
          Positioned(
            bottom: 100,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(10),
              color: Colors.black54,
              child: const Text(
                "Apunta al QR para ver el modelo 3D",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),

          if (_modelVisible)
            Container(
              color: Colors.black,
              child: Stack(
                children: [
                  const ModelViewer(src: 'assets/models/zorro.glb', autoRotate: true, cameraControls: true),
                  Positioned(bottom: 30, right: 30, child: FloatingActionButton(onPressed: () { setState(() => _modelVisible = false); _controller.start(); }, child: const Icon(Icons.close))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}