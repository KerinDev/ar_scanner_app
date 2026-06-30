import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

class Scanner3D extends StatefulWidget {
  const Scanner3D({super.key});

  @override
  State<Scanner3D> createState() => _Scanner3DState();
}

class _Scanner3DState extends State<Scanner3D> {
  final MobileScannerController _controller = MobileScannerController();
  bool _mostrarModelo = false;

  void _onDetect(BarcodeCapture capture) {
    if (_mostrarModelo) return;
    
    final String? valor = capture.barcodes.first.rawValue?.toLowerCase();
    
    // --- VALIDACIÓN ESTRICTA ---
    if (valor == null) return;

    if (valor.contains('zorro')) {
      // Es un objeto 3D válido
      setState(() => _mostrarModelo = true);
      _controller.stop();
    } else {
      // Es un QR equivocado (ej: un PDF), lo rechazamos
      _mostrarError("Error: Este QR no es un objeto 3D válido.");
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Visor 3D")),
      body: Stack(
        children: [
          MobileScanner(onDetect: _onDetect),
          if (_mostrarModelo)
            Container(
              color: Colors.black,
              child: Stack(
                children: [
                  const ModelViewer(src: 'assets/models/zorro.glb', autoRotate: true, cameraControls: true),
                  Positioned(top: 40, right: 20, child: IconButton(icon: const Icon(Icons.close, color: Colors.white, size: 40), onPressed: () { setState(() => _mostrarModelo = false); _controller.start(); })),
                ],
              ),
            ),
        ],
      ),
    );
  }
}