import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../services/tflite_service.dart';
import 'result_page.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isLoading = false;
  File? _imageFile;
  String? _prediction;
  late TFLiteService _tfliteService;
  bool _isModelReady = false;
  double _uploadProgress = 0.0;
  int _predictionTime = 0;
  String _appMode = 'offline'; // 'online' or 'offline'
  bool _isOnline = true;
  bool _fallbackToOnline = false;

  final Map<String, Map<String, String>> diseaseInfo = {
    "Powdery Mildew": {
      "title": "Powdery Mildew",
      "description":
          "Disebabkan oleh jamur 'Podosphaera aphanis', muncul sebagai lapisan putih seperti bedak pada daun. Menyukai kondisi hangat dan lembap.",
      "solution":
          "Gunakan fungisida sulfur atau kalium bikarbonat. Tingkatkan sirkulasi udara. Hindari penyiraman malam hari.",
    },
    "Blossom Blight": {
      "title": "Blossom Blight",
      "description":
          "Disebabkan oleh 'Botrytis cinerea', menyerang bunga saat cuaca lembap. Bunga berubah coklat dan layu.",
      "solution":
          "Buang bunga yang terinfeksi. Gunakan fungisida seperti klorotalonil. Jaga jarak antar tanaman dan drainase.",
    },
    "Angular Leaf Spot": {
      "title": "Angular Leaf Spot",
      "description":
          "Disebabkan oleh 'Xanthomonas fragariae'. Gejala berupa bercak bening berbentuk sudut pada daun.",
      "solution":
          "Gunakan bibit sehat. Semprot dengan fungisida tembaga. Kurangi kelembapan dengan irigasi tetes.",
    },
    "Gray Mold": {
      "title": "Gray Mold",
      "description":
          "Disebabkan oleh 'Botrytis cinerea', menyebabkan lapisan abu-abu berbulu pada buah dan bunga.",
      "solution":
          "Pangkas bagian terinfeksi. Gunakan fungisida sebelum berbunga. Jaga agar buah tidak menyentuh tanah.",
    },
    "Calcium Deficiency": {
      "title": "Calcium Deficiency",
      "description":
          "Daun muda menunjukkan gejala 'tip burn'. Kekurangan kalsium karena transpor terganggu saat kelembapan tinggi.",
      "solution":
          "Aplikasikan pupuk kalsium cair. Perbaiki drainase dan ventilasi. Hindari pupuk nitrogen berlebih.",
    },
    "Leaf Spot": {
      "title": "Leaf Spot",
      "description":
          "Disebabkan oleh 'Mycosphaerella fragariae', menimbulkan bercak ungu di daun dan menghambat fotosintesis.",
      "solution":
          "Buang daun terinfeksi. Gunakan fungisida seperti mancozeb. Lakukan rotasi tanaman dan sanitasi rutin.",
    },
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    _initializeTFLite();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _tfliteService.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras!.isNotEmpty) {
        _controller = CameraController(
          _cameras![0],
          ResolutionPreset.high,
        );
        await _controller!.initialize();
        if (mounted) {
          setState(() {});
        }
      }
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  Future<void> _initializeTFLite() async {
    try {
      _tfliteService = TFLiteService();
      await _tfliteService.loadModel();
      setState(() {
        _isModelReady = _tfliteService.isModelLoaded;
      });
    } catch (e) {
      print('Error initializing TFLite: $e');
      setState(() {
        _fallbackToOnline = true;
        _appMode = 'online';
      });
    }
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    try {
      final XFile picture = await _controller!.takePicture();
      setState(() {
        _imageFile = File(picture.path);
      });
    } catch (e) {
      print('Error taking picture: $e');
      _showErrorDialog('Gagal mengambil foto');
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _imageFile = File(image.path);
      });
    }
  }

  Future<String> _saveImageToPermanentStorage(String originalPath) async {
    try {
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String fileName =
          'berrycare_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String permanentPath = path.join(appDir.path, fileName);

      final File originalFile = File(originalPath);
      await originalFile.copy(permanentPath);

      return permanentPath;
    } catch (e) {
      throw Exception('Gagal menyimpan gambar: $e');
    }
  }

  Future<void> _handlePredict() async {
    if (_imageFile == null) {
      _showErrorDialog('Gambar belum dipilih');
      return;
    }

    setState(() {
      _isLoading = true;
      _uploadProgress = 0.0;
    });

    try {
      final Stopwatch stopwatch = Stopwatch()..start();

      // Read image bytes
      final Uint8List imageBytes = await _imageFile!.readAsBytes();

      List<double> results;
      if (_appMode == 'offline' && _isModelReady) {
        // Local prediction
        results = await _tfliteService.predictFromImageBytes(imageBytes);
      } else {
        // For now, we'll use local prediction as fallback
        // You can implement online prediction here
        results = await _tfliteService.predictFromImageBytes(imageBytes);
      }

      stopwatch.stop();
      _predictionTime = stopwatch.elapsedMilliseconds;

      if (results.isNotEmpty) {
        // Find the class with highest confidence
        final int maxIndex =
            results.indexOf(results.reduce((a, b) => a > b ? a : b));
        final List<String> classNames = [
          'Angular Leaf Spot',
          'Blossom Blight', 
          'Calcium Deficiency',
          'Gray Mold',
          'Leaf Spot',
          'Powdery Mildew'
        ];

        if (maxIndex < classNames.length) {
          final String predictedClass = classNames[maxIndex];
          final double confidence = results[maxIndex] * 100;

          // Save image permanently
          final String permanentPath =
              await _saveImageToPermanentStorage(_imageFile!.path);

          // Navigate to result screen
          if (mounted) {
            _showResultDialog(predictedClass, confidence);
          }
        }
      } else {
        _showErrorDialog('Gagal melakukan prediksi');
      }
    } catch (e) {
      _showErrorDialog('Error prediksi: $e');
    } finally {
      setState(() {
        _isLoading = false;
        _uploadProgress = 0.0;
      });
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _toggleCameraFacing() {
    if (_cameras != null && _cameras!.length > 1) {
      final int currentIndex = _cameras!.indexOf(_controller!.description);
      final int nextIndex = (currentIndex + 1) % _cameras!.length;

      _controller?.dispose();
      _controller = CameraController(
        _cameras![nextIndex],
        ResolutionPreset.high,
      );
      _controller!.initialize().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  void _toggleMode() {
    if (!_isModelReady && _appMode == 'online') {
      _showErrorDialog('Mode offline tidak tersedia. Model gagal dimuat.');
      return;
    }
    setState(() {
      _appMode = _appMode == 'online' ? 'offline' : 'online';
    });
  }

  Widget _buildModeToggle() {
    return Positioned(
      top: 60,
      right: 20,
      child: GestureDetector(
        onTap: _toggleMode,
        child: Container(
          width: 80,
          height: 35,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.grey[300],
          ),
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 200),
                left: _appMode == 'online' ? 45 : 5,
                top: 5,
                child: Container(
                  width: 25,
                  height: 25,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: Icon(
                    _appMode == 'online' ? Icons.public : Icons.save_alt,
                    size: 16,
                    color: const Color(0xFF8B0000),
                  ),
                ),
              ),
              Positioned(
                left: _appMode == 'online' ? 8 : 30,
                top: 8,
                child: Text(
                  _appMode == 'online' ? 'Online' : 'Offline',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _appMode == 'online'
                        ? Colors.green[700]
                        : const Color(0xFF8B0000),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModelStatus() {
    return Positioned(
      top: 105,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isModelReady ? '✅ Model Siap' : '❌ Error Model',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
            if (_fallbackToOnline && _appMode == 'offline')
              const Text(
                'Beralih ke online',
                style: TextStyle(color: Colors.yellow, fontSize: 10),
              ),
            if (_predictionTime > 0)
              Text(
                'Waktu: ${(_predictionTime / 1000).toStringAsFixed(2)}s',
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
          ],
        ),
      ),
    );
  }

  void _showResultDialog(String prediction, double confidence) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResultPage(
          prediction: prediction,
          confidence: confidence,
          imageUri: _imageFile!.path,
          message: diseaseInfo[prediction]?['description'] ?? 'Tidak ada informasi tersedia', // Gunakan diseaseInfo
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera or Image Preview
          if (_imageFile == null)
            Positioned.fill(
              child: CameraPreview(_controller!),
            )
          else
            Positioned.fill(
              child: Image.file(_imageFile!, fit: BoxFit.cover),
            ),

          // Back Button
          Positioned(
            top: 40,
            left: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5DC),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    '←',
                    style: TextStyle(
                      fontSize: 24,
                      color: Color(0xFF8B0000),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Flip Camera Button
          if (_imageFile == null)
            Positioned(
              top: 40,
              right: 20,
              child: GestureDetector(
                onTap: _toggleCameraFacing,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Center(
                    child: Text(
                      '🔄',
                      style: TextStyle(fontSize: 20),
                    ),
                  ),
                ),
              ),
            ),

          // Mode Toggle
          _buildModeToggle(),

          // Model Status
          _buildModelStatus(),

          // Bottom Controls
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: _imageFile == null
                ? Center(
                    child: GestureDetector(
                      onTap: _takePicture,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white30,
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: _isLoading ? null : _handlePredict,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8AA75A),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 30, vertical: 15),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text(
                                'Prediksi',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                      ),
                      ElevatedButton(
                        onPressed: () => setState(() => _imageFile = null),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF5F5DC),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 30, vertical: 15),
                        ),
                        child: const Text(
                          'Ambil Lagi',
                          style: TextStyle(
                              color: Color(0xFF6B4F4F),
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
          ),

          // Loading Overlay
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}
