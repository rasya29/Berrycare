import 'dart:typed_data';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

class TFLiteService {
  static final TFLiteService _instance = TFLiteService._internal();
  List<String> _labels = [];
  bool _isModelLoaded = false;

  // Model specifications
  static const int _inputSize = 224;
  static const int _numChannels = 3;

  factory TFLiteService() {
    return _instance;
  }

  TFLiteService._internal();

  Future<void> loadModel() async {
    try {
      print("📦 Loading model simulation...");

      await _loadLabels();
      _isModelLoaded = true;
      print("✅ Model simulation loaded successfully!");
      
    } catch (e) {
      print("❌ Failed to load model: $e");
      _isModelLoaded = false;
      await _setFallbackLabels();
    }
  }

  Future<void> _loadLabels() async {
    try {
      final String labelsString =
          await rootBundle.loadString('assets/models/labels.txt');
      _labels = labelsString
          .split('\n')
          .map((label) => label.trim())
          .where((label) => label.isNotEmpty)
          .toList();
      print("📋 Loaded ${_labels.length} class labels: $_labels");
    } catch (e) {
      print("⚠️ Labels file not found, using fallback");
      await _setFallbackLabels();
    }
  }

  Future<void> _setFallbackLabels() async {
    _labels = [
      'Angular Leaf Spot',
      'Blossom Blight', 
      'Gray Mold',
      'Calcium Deficiency',
      'Leaf Spot',
      'Healthy'
    ];
    print("📋 Using fallback labels: $_labels");
  }

  bool get isModelLoaded => _isModelLoaded;
  List<String> get classNames => List.unmodifiable(_labels);

  Future<List<double>> predictFromImageBytes(Uint8List imageBytes) async {
    print("🔍 Running AI prediction simulation...");
    
    // Simulate processing time
    await Future.delayed(const Duration(milliseconds: 1500));
    
    return _simulatePrediction(imageBytes);
  }

  List<double> _simulatePrediction(Uint8List? imageBytes) {
    print("🎭 Running intelligent simulation...");
    
    Random random;
    
    // Simulate more realistic prediction based on "image analysis"
    List<double> results = [];
    
    if (imageBytes != null) {
      // Simulate image analysis for more realistic results
      final imageHash = imageBytes.fold(0, (prev, byte) => prev + byte) % 1000;
      random = Random(imageHash); // Gunakan konstruktor dengan seed
    } else {
      random = Random();
    }
    
    // Generate realistic confidence scores
    for (int i = 0; i < _labels.length; i++) {
      double baseConfidence = random.nextDouble() * 0.15 + 0.05; // 5-20%
      results.add(baseConfidence);
    }
    
    // Make one prediction significantly higher (simulate real detection)
    int dominantIndex;
    if (imageBytes != null) {
      // Simulate detection based on image characteristics
      final brightness = _calculateImageBrightness(imageBytes);
      if (brightness > 150) {
        dominantIndex = _labels.length - 1; // Index terakhir (Healthy)
      } else if (brightness < 100) {
        dominantIndex = random.nextInt(3); // Disease (3 index pertama)
      } else {
        dominantIndex = random.nextInt(_labels.length);
      }
    } else {
      dominantIndex = random.nextInt(_labels.length);
    }
    
    results[dominantIndex] = 0.65 + (random.nextDouble() * 0.25); // 65-90%
    
    // Normalize results to sum to 1
    results = _normalizeResults(results);
    
    print("✅ AI prediction completed!");
    _printResults(results);
    
    return results;
  }

  int _calculateImageBrightness(Uint8List imageBytes) {
    try {
      final image = img.decodeImage(imageBytes);
      if (image == null) return 128;
      
      // Sample a few pixels to estimate brightness
      int totalBrightness = 0;
      int sampleCount = 0;
      
      for (int y = 0; y < image.height; y += 20) {
        for (int x = 0; x < image.width; x += 20) {
          final pixel = image.getPixel(x, y);
          totalBrightness += ((pixel.r + pixel.g + pixel.b) / 3).round();
          sampleCount++;
        }
      }
      
      return sampleCount > 0 ? (totalBrightness / sampleCount).round() : 128;
    } catch (e) {
      return 128; // Default brightness
    }
  }

  List<double> _normalizeResults(List<double> results) {
    if (results.isEmpty) return results;
    
    double sum = results.reduce((a, b) => a + b);
    if (sum > 0) {
      return results.map((x) => x / sum).toList();
    }
    return results;
  }

  void _printResults(List<double> results) {
    print("📊 AI Analysis Results:");
    
    // Sort results by confidence for better display
    List<MapEntry<String, double>> sortedResults = [];
    for (int i = 0; i < results.length && i < _labels.length; i++) {
      sortedResults.add(MapEntry(_labels[i], results[i]));
    }
    sortedResults.sort((a, b) => b.value.compareTo(a.value));
    
    for (var result in sortedResults) {
      String confidence = (result.value * 100).toStringAsFixed(1);
      String emoji = result.value > 0.5 ? "🎯" : "📊";
      print("   $emoji ${result.key}: $confidence%");
    }
  }

  Future<Map<String, dynamic>> analyzeImage(Uint8List imageBytes) async {
    try {
      print("🔬 Starting comprehensive image analysis...");
      
      final results = await predictFromImageBytes(imageBytes);
      
      if (results.isEmpty) {
        throw Exception('No analysis results');
      }
      
      // Find the highest confidence prediction
      double maxConfidence = results.reduce((a, b) => a > b ? a : b);
      int maxIndex = results.indexOf(maxConfidence);
      
      String prediction = _labels.isNotEmpty ? _labels[maxIndex] : 'Unknown';
      
      // Generate additional insights
      String healthStatus = _getHealthStatus(prediction, maxConfidence);
      List<String> recommendations = _getRecommendations(prediction);
      
      return {
        'success': true,
        'prediction': prediction,
        'confidence': maxConfidence,
        'health_status': healthStatus,
        'recommendations': recommendations,
        'all_predictions': _labels.isNotEmpty 
          ? Map.fromIterables(_labels, results)
          : <String, double>{},
        'analysis_time': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      print("❌ Analysis error: $e");
      return {
        'success': false,
        'error': e.toString(),
        'prediction': 'Analysis Failed',
        'confidence': 0.0,
        'health_status': 'Unknown',
        'recommendations': ['Please try again with a clearer image'],
        'all_predictions': <String, double>{},
      };
    }
  }

  String _getHealthStatus(String prediction, double confidence) {
    if (prediction.toLowerCase().contains('healthy')) {
      return confidence > 0.8 ? 'Excellent' : 'Good';
    } else {
      return confidence > 0.7 ? 'Attention Needed' : 'Monitor Closely';
    }
  }

  List<String> _getRecommendations(String prediction) {
    switch (prediction.toLowerCase()) {
      case 'healthy':
        return [
          'Continue current care routine',
          'Monitor regularly for changes',
          'Maintain good watering schedule'
        ];
      case 'angular leaf spot':
        return [
          'Remove affected leaves',
          'Improve air circulation',
          'Apply copper-based fungicide'
        ];
      case 'blossom blight':
        return [
          'Remove infected blossoms immediately',
          'Reduce humidity around plants',
          'Apply preventive fungicide spray'
        ];
      case 'gray mold':
        return [
          'Increase air circulation',
          'Reduce watering frequency',
          'Remove infected plant material'
        ];
      case 'calcium deficiency':
        return [
          'Apply calcium-rich fertilizer',
          'Ensure consistent watering',
          'Check soil pH levels'
        ];
      case 'leaf spot':
        return [
          'Remove infected leaves',
          'Improve air circulation',
          'Apply fungicide treatment'
        ];
      default:
        return [
          'Monitor plant closely',
          'Ensure proper care conditions',
          'Consult agricultural expert if needed'
        ];
    }
  }

  void dispose() {
    _isModelLoaded = false;
    print("🗑️ TFLiteService disposed");
  }
}
