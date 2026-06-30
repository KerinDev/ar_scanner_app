import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

void main() {
  runApp(const ArScannerApp());
}

class ArScannerApp extends StatelessWidget {
  const ArScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AR Dashboard',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1E1E1E),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2C2C2C),
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const MainMenuScreen(),
    );
  }
}

// -------------------------------------------------------------------
// CONFIGURACIÓN DE MODELOS 3D
// -------------------------------------------------------------------
// Relación entre el texto del QR y el archivo 3D.
const Map<String, String> kModelos3DValidos = {
  'zorro': 'assets/models/zorro.glb',
  'balon': 'assets/models/balon.glb',
  'sena': 'assets/models/sena.glb',
};

// -------------------------------------------------------------------
// CONFIGURACIÓN DE DOCUMENTOS (HOJAS DE VIDA) VÁLIDOS
// -------------------------------------------------------------------
// Relación entre el texto del QR y el archivo PDF correspondiente.
// Si agregas otra hoja de vida, solo añade una línea nueva aquí.
const Map<String, String> kDocumentosValidos = {
  'bryam': 'assets/pdfs/bryam.pdf',
  'jeremias': 'assets/pdfs/jeremias.pdf',
  'kerin': 'assets/pdfs/kerin.pdf',
};

// -------------------------------------------------------------------
// PANTALLA 1: MENÚ PRINCIPAL
// -------------------------------------------------------------------
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simulador RA & CV', style: TextStyle(fontWeight: FontWeight.bold))),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.qr_code_scanner, size: 100, color: Colors.white54),
            const SizedBox(height: 40),
            _buildActionCard(context, 'Escanear Hoja de Vida', Icons.contact_page, Colors.green, 'cv'),
            const SizedBox(height: 20),
            _buildActionCard(context, 'Escanear Objeto 3D', Icons.view_in_ar, Colors.orange, '3d'),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon, Color color, String mode) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => FullScreenScanner(mode: mode, title: title))),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withAlpha(128), width: 2),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(width: 20),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------
// PANTALLA 2: ESCÁNER A PANTALLA COMPLETA
// -------------------------------------------------------------------
class FullScreenScanner extends StatefulWidget {
  final String mode;
  final String title;
  const FullScreenScanner({super.key, required this.mode, required this.title});

  @override
  State<FullScreenScanner> createState() => _FullScreenScannerState();
}

class _FullScreenScannerState extends State<FullScreenScanner> {
  final MobileScannerController cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _isProcessing = false;
  String? _modeloPath;

  Future<void> _procesarCodigo(BarcodeCapture capture) async {
    if (_isProcessing || _modeloPath != null) return;

    final String? valorLeido = capture.barcodes.first.rawValue;
    if (valorLeido == null || valorLeido.isEmpty) return;

    setState(() => _isProcessing = true);
    final String valorLimpio = valorLeido.trim().toLowerCase();

    // MODO 3D
    if (widget.mode == '3d') {
      final String? rutaModelo = kModelos3DValidos[valorLimpio];

      if (rutaModelo == null) {
        _mostrarErrorYReiniciar('QR no reconocido. Intenta con un código de objeto válido.');
        return;
      }

      setState(() => _modeloPath = rutaModelo);
      return;
    }

    // MODO CV (hoja de vida / PDF)
    if (widget.mode == 'cv') {
      // Si es un link externo, lo abrimos en el navegador
      if (valorLeido.startsWith('http')) {
        await launchUrl(Uri.parse(valorLeido), mode: LaunchMode.externalApplication);
        if (mounted) Navigator.pop(context);
        return;
      }

      // VALIDACIÓN: solo navegamos si el QR corresponde a un documento conocido
      final String? rutaPdf = kDocumentosValidos[valorLimpio];

      if (rutaPdf == null) {
        _mostrarErrorYReiniciar('QR no válido. Escanea el código de una hoja de vida registrada.');
        return;
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => VisorPDFScreen(
              pdfPath: rutaPdf,
              nombreDocumento: valorLimpio,
            ),
          ),
        );
      }
      return;
    }

    // Seguridad extra: modo desconocido
    _mostrarErrorYReiniciar('Modo de escaneo no reconocido.');
  }

  void _mostrarErrorYReiniciar(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red.shade700),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isProcessing = false);
    });
  }

  void _reiniciarEscaneo() {
    setState(() {
      _modeloPath = null;
      _isProcessing = false;
    });
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(controller: cameraController, onDetect: _procesarCodigo),
          if (_modeloPath == null) _buildScanFrame(),
          if (_modeloPath != null) _buildModelo3DOverlay(),
        ],
      ),
    );
  }

  Widget _buildScanFrame() {
    final String mensaje = widget.mode == '3d'
        ? 'Apunta al QR del objeto'
        : 'Apunta al QR del documento';

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 250, height: 250,
            decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 2)),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
            child: Text(mensaje, style: const TextStyle(color: Colors.white, fontSize: 14)),
          ),
        ],
      ),
    );
  }

  Widget _buildModelo3DOverlay() {
    return Stack(
      children: [
        ModelViewer(
          key: ValueKey(_modeloPath),
          src: _modeloPath!,
          autoRotate: true,
          cameraControls: true,
          backgroundColor: Colors.transparent,
        ),
        Positioned(
          bottom: 30, right: 20,
          child: FloatingActionButton(
            onPressed: _reiniciarEscaneo,
            child: const Icon(Icons.close),
          ),
        ),
      ],
    );
  }
}

// -------------------------------------------------------------------
// VISORES
// -------------------------------------------------------------------
class VisorPDFScreen extends StatelessWidget {
  final String pdfPath;
  final String nombreDocumento;
  const VisorPDFScreen({super.key, required this.pdfPath, required this.nombreDocumento});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(nombreDocumento)),
      body: SfPdfViewer.asset(pdfPath),
    );
  }
}