import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/tflite_service.dart';
import 'result_page.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  File? _imageFile;
  bool _isLoading = false;
  late TFLiteService _tfliteService;
  bool _isModelReady = false;

  final ImagePicker _picker = ImagePicker();

  final List<String> classNames = [
    'Angular Leaf Spot',
    'Blossom Blight',
    'Calcium Deficiency',
    'Gray Mold',
    'Leaf Spot',
    'Powdery Mildew'
  ];

  @override
  void initState() {
    super.initState();
    _initializeTFLite();
  }

  @override
  void dispose() {
    _tfliteService.dispose();
    super.dispose();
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
      _showErrorDialog('Gagal memuat model prediksi');
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _imageFile = File(image.path);
        });
      }
    } catch (e) {
      _showErrorDialog('Gagal mengambil gambar dari galeri');
    }
  }

  Future<void> _handlePredict() async {
    if (_imageFile == null) {
      _showErrorDialog('Silakan pilih gambar terlebih dahulu');
      return;
    }

    if (!_isModelReady) {
      _showErrorDialog('Model prediksi belum siap');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Read image bytes
      final Uint8List imageBytes = await _imageFile!.readAsBytes();

      // Predict
      final List<double> results = await _tfliteService.predictFromImageBytes(imageBytes);

      if (results.isNotEmpty) {
        // Find the class with highest confidence
        final int maxIndex = results.indexOf(results.reduce((a, b) => a > b ? a : b));

        if (maxIndex < classNames.length) {
          final String predictedClass = classNames[maxIndex];
          final double confidence = results[maxIndex] * 100;

          // Navigate to result page
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ResultPage(
                  prediction: predictedClass,
                  confidence: confidence,
                  imageUri: _imageFile!.path,
                  message: 'Prediksi dari galeri',
                ),
              ),
            );
          }
        }
      } else {
        _showErrorDialog('Gagal melakukan prediksi');
      }
    } catch (e) {
      print('Error predicting: $e');
      _showErrorDialog('Error prediksi: $e');
    } finally {
      setState(() {
        _isLoading = false;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5E4),
      appBar: AppBar(
        title: const Text('Pilih Gambar'),
        backgroundColor: const Color(0xFF8AA75A),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Model Status
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isModelReady ? Colors.green[50] : Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _isModelReady ? Colors.green : Colors.red,
                ),
              ),
              child: Text(
                _isModelReady ? '✅ Model siap untuk prediksi' : '❌ Model belum siap',
                style: TextStyle(
                  color: _isModelReady ? Colors.green[700] : Colors.red[700],
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 20),

            // Image Container
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: _imageFile == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_outlined,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada gambar yang dipilih',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tekan tombol "Pilih Gambar" untuk memilih foto stroberi',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.file(
                          _imageFile!,
                          fit: BoxFit.contain,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),

            // Buttons
            Row(
              children: [
                // Pick Image Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _pickImageFromGallery,
                    icon: const Icon(Icons.photo_library),
                    label: Text(_imageFile == null ? 'Pilih Gambar' : 'Ganti Gambar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8AA75A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),

                if (_imageFile != null) ...[
                  const SizedBox(width: 15),
                  // Predict Button
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: (_isLoading || !_isModelReady) ? null : _handlePredict,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.analytics),
                      label: Text(_isLoading ? 'Memproses...' : 'Prediksi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B0000),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 10),

            // Info Text
            if (_imageFile != null && !_isModelReady)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Menunggu model siap untuk prediksi...',
                  style: TextStyle(
                    color: Colors.orange[700],
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}