import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'camera_page.dart';
import 'gallery_page.dart'; // Tambahkan import ini

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final funFact = {
    "category": "STRAWBERRY FACTS",
    "title": "Do you know?",
    "content":
        "The red color of the strawberry is due to the anthocyanins found in its plant cells.",
    "sourceUrl": "https://www.sciencefocus.com/nature/",
    "moreUrl": null,
  };

  final ImagePicker _picker = ImagePicker();

  void _pickImageFromGallery() async {
    // Langsung navigate ke gallery page
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const GalleryPage()),
    );
  }

  void _openUrl(String? url) async {
    if (url == null) return;
    // Implement with url_launcher package
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5E4),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 90),
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildHeader(),
            _buildFunFactCard(),
            _buildTipsSection(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 25,
            backgroundImage: AssetImage('assets/images/avatar.png'),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              "Hello!",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6b4f4f),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline, color: Color(0xFF6b4f4f)),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildFunFactCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF90A17D),
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(funFact["title"] ?? "",
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18)),
          const SizedBox(height: 6),
          Text(funFact["content"] ?? "",
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 12),
          Row(
            children: [
              if (funFact["moreUrl"] != null)
                _buildCardButton("More", () => _openUrl(funFact["moreUrl"])),
              _buildCardButton("Source", () => _openUrl(funFact["sourceUrl"])),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildCardButton(String label, VoidCallback onPressed) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          foregroundColor: const Color(0xFF6b4f4f),
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        ),
        onPressed: onPressed,
        child: Text(label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildTipsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Strawberry Image
          SizedBox(
            width: 100,
            child: Image.asset(
              'assets/images/stroberi2.png',
              height: 380,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 20),
          // Tips Box
          Expanded(
            child: Container(
              height: 300,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFF90A17D),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Tips",
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  const SizedBox(height: 10),
                  _buildTipItem(
                      icon: FontAwesomeIcons.camera,
                      text: "Use camera to scan.",
                      onTap: () {
                        // TODO: Navigate to camera screen
                      }),
                  _buildTipItem(
                      icon: Icons.file_upload,
                      text: "Upload image from your gallery.",
                      onTap: _pickImageFromGallery),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipItem(
      {required IconData icon,
      required String text,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Color(0xFF6b4f4f), size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Container(
        height: 70,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              offset: Offset(0, -2),
              blurRadius: 6,
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(Icons.info_outline, color: Color(0xFF6b4f4f)),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(FontAwesomeIcons.cameraRetro,
                  color: Color(0xFF6b4f4f)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CameraPage()),
                );
              },
            ),
            IconButton(
              icon:
                  const Icon(Icons.add_box_outlined, color: Color(0xFF6b4f4f)),
              onPressed: _pickImageFromGallery,
            ),
          ],
        ),
      ),
    );
  }
}
