import 'dart:io';
import 'package:flutter/material.dart';

class ResultPage extends StatefulWidget {
  final String prediction;
  final double confidence;
  final String imageUri;
  final String? message;

  const ResultPage({
    super.key,
    required this.prediction,
    required this.confidence,
    required this.imageUri,
    this.message,
  });

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> with TickerProviderStateMixin {
  bool _isLoading = true;
  bool _hasImageError = false;
  bool _isDescriptionExpanded = true;
  bool _isSolutionExpanded = true;
  int _imageReloadKey = 0;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final Map<String, Map<String, String>> diseaseInfo = {
    "Powdery Mildew": {
      "title": "Embun Tepung (Powdery Mildew)",
      "description":
          "Penyakit ini disebabkan oleh jamur 'Podosphaera aphanis' yang menginfeksi tanaman stroberi. "
              "Gejala utama berupa lapisan putih seperti tepung yang menutupi permukaan daun, tangkai, dan bunga. "
              "Serangan berat dapat menyebabkan daun mengering, pertumbuhan terhambat, dan kualitas buah menurun.",
      "solution":
          "1. Aplikasikan fungisida berbahan aktif sulfur sesuai dosis\n"
              "2. Tingkatkan sirkulasi udara dengan mengatur jarak tanam\n"
              "3. Hindari penyiraman di malam hari\n"
              "4. Buang bagian tanaman yang terinfeksi\n"
              "5. Jaga kebersihan kebun secara rutin",
    },
    "Blossom Blight": {
      "title": "Busuk Bunga (Blossom Blight)",
      "description":
          "Penyakit busuk bunga disebabkan oleh jamur 'Botrytis cinerea'. "
              "Infeksi dimulai dari bunga yang berubah warna menjadi cokelat dan layu. "
              "Serangan dapat meluas ke tangkai bunga dan buah muda.",
      "solution": "1. Segera buang bunga yang terinfeksi\n"
          "2. Gunakan fungisida klorotalonil\n"
          "3. Perbaiki sirkulasi udara\n"
          "4. Perbaiki sistem drainase\n"
          "5. Lakukan pemangkasan rutin",
    },
    "Angular Leaf Spot": {
      "title": "Bercak Daun Bersudut (Angular Leaf Spot)",
      "description":
          "Penyakit bakterial yang menyebabkan bercak bening berbentuk sudut pada daun. "
              "Bercak terlihat tembus cahaya dan dapat berubah menjadi cokelat kemerahan. "
              "Menyebar cepat saat kondisi lembab.",
      "solution": "1. Gunakan bibit sehat dan bersertifikat\n"
          "2. Aplikasikan fungisida tembaga\n"
          "3. Gunakan sistem irigasi tetes\n"
          "4. Hindari penyiraman dari atas\n"
          "5. Jaga kebersihan alat",
    },
    "Gray Mold": {
      "title": "Kapang Abu-abu (Gray Mold)",
      "description":
          "Penyakit yang menyebabkan lapisan abu-abu berbulu pada buah. "
              "Bunga dan buah dapat membusuk dan infeksi menyebar saat lembab. "
              "Buah menjadi lunak dan berair.",
      "solution": "1. Pangkas bagian terinfeksi\n"
          "2. Jaga sirkulasi udara\n"
          "3. Aplikasikan fungisida\n"
          "4. Hindari kontak buah dengan tanah\n"
          "5. Jaga kebersihan kebun",
    },
    "Calcium Deficiency": {
      "title": "Defisiensi Kalsium",
      "description": "Gangguan nutrisi yang menyebabkan ujung daun terbakar. "
          "Pertumbuhan tanaman terhambat dan daun dapat menggulung. "
          "Buah tidak berkembang dengan baik.",
      "solution": "1. Aplikasikan pupuk kalsium\n"
          "2. Gunakan kapur pertanian\n"
          "3. Perbaiki drainase\n"
          "4. Atur pH tanah\n"
          "5. Monitor kelembaban",
    },
    "Leaf Spot": {
      "title": "Bercak Daun (Leaf Spot)",
      "description": "Penyakit yang menyebabkan bercak ungu pada daun. "
          "Pusat bercak mengering dan daun dapat menguning. "
          "Fotosintesis terhambat dan daun rontok.",
      "solution": "1. Buang daun terinfeksi\n"
          "2. Gunakan fungisida mancozeb\n"
          "3. Lakukan rotasi tanaman\n"
          "4. Atur jarak tanam\n"
          "5. Hindari penyiraman berlebih",
    },
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _processImage();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _processImage() async {
    setState(() {
      _isLoading = true;
      _hasImageError = false;
    });

    try {
      // Simulate loading time
      await Future.delayed(const Duration(milliseconds: 500));

      // Check if file exists
      if (widget.imageUri.isNotEmpty) {
        final file = File(widget.imageUri);
        if (await file.exists()) {
          setState(() {
            _hasImageError = false;
            _isLoading = false;
          });
          _animationController.forward();
        } else {
          setState(() {
            _hasImageError = true;
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _hasImageError = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _hasImageError = true;
        _isLoading = false;
      });
    }
  }

  void _handleImageReload() {
    setState(() {
      _imageReloadKey++;
    });
    _processImage();
  }

  void _toggleDescription() {
    setState(() {
      _isDescriptionExpanded = !_isDescriptionExpanded;
    });
  }

  void _toggleSolution() {
    setState(() {
      _isSolutionExpanded = !_isSolutionExpanded;
    });
  }

  Map<String, String>? get _diseaseData => diseaseInfo[widget.prediction];

  Widget _buildImageSection() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFF8B0000), width: 2),
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: SizedBox(
          height: 300,
          width: double.infinity,
          child: _isLoading
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Color(0xFF8B0000)),
                      SizedBox(height: 10),
                      Text(
                        'Memuat gambar...',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : _hasImageError
                  ? Container(
                      color: Colors.grey[100],
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.broken_image,
                              size: 48,
                              color: Color(0xFF8B0000),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Gagal memuat gambar',
                              style: TextStyle(
                                color: Color(0xFF8B0000),
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton.icon(
                              onPressed: _handleImageReload,
                              icon: const Icon(Icons.refresh,
                                  color: Colors.white),
                              label: const Text(
                                'Muat Ulang',
                                style: TextStyle(color: Colors.white),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF8B0000),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Stack(
                      children: [
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: Image.file(
                            File(widget.imageUri),
                            key: ValueKey(_imageReloadKey),
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                setState(() {
                                  _hasImageError = true;
                                });
                              });
                              return Container();
                            },
                          ),
                        ),
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.refresh,
                                color: Color(0xFF8B0000),
                                size: 24,
                              ),
                              onPressed: _handleImageReload,
                            ),
                          ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5DC),
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Disease Title
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFA9C57D),
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Text(
              _diseaseData?['title'] ??
                  'Penyakit Tidak Dikenal (${widget.prediction})',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E4514),
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 15),

          // Confidence Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  widget.confidence > 0
                      ? 'Tingkat Akurasi Deteksi: ${widget.confidence.toStringAsFixed(1)}%'
                      : 'Tingkat akurasi tidak tersedia',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                  textAlign: TextAlign.center,
                ),
                if (widget.message != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    widget.message!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1B5E20),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 15),

          // Detail Container
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 1,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                // Description Section
                InkWell(
                  onTap: _toggleDescription,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Keterangan Penyakit:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4A4A4A),
                            ),
                          ),
                        ),
                        Icon(
                          _isDescriptionExpanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                          color: const Color(0xFF8B0000),
                          size: 24,
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedCrossFade(
                  firstChild: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(bottom: 15),
                    child: Text(
                      _diseaseData?['description'] ??
                          'Informasi tidak tersedia',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF333333),
                        height: 1.5,
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ),
                  secondChild: const SizedBox.shrink(),
                  crossFadeState: _isDescriptionExpanded
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
                  duration: const Duration(milliseconds: 200),
                ),

                // Solution Section
                InkWell(
                  onTap: _toggleSolution,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                    margin: const EdgeInsets.only(top: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Solusi Penanganan:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF8B0000),
                            ),
                          ),
                        ),
                        Icon(
                          _isSolutionExpanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                          color: const Color(0xFF8B0000),
                          size: 24,
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedCrossFade(
                  firstChild: Container(
                    width: double.infinity,
                    child: Text(
                      _diseaseData?['solution'] ?? 'Solusi tidak tersedia',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF333333),
                        height: 1.5,
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ),
                  secondChild: const SizedBox.shrink(),
                  crossFadeState: _isSolutionExpanded
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
                  duration: const Duration(milliseconds: 200),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFFAF0E6),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Color(0xFF8B0000)),
              SizedBox(height: 10),
              Text(
                'Memuat hasil deteksi...',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAF0E6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back Button
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 20),
                  child: const Text(
                    '←',
                    style: TextStyle(
                      fontSize: 24,
                      color: Color(0xFF301B28),
                    ),
                  ),
                ),
              ),

              // Header
              const Text(
                'Hasil Deteksi Penyakit',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8B0000),
                ),
                textAlign: TextAlign.center,
              ),

              // Image Section
              _buildImageSection(),

              // Result Card
              _buildResultCard(),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
