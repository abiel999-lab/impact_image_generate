import 'package:flutter/material.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';

class ImageCard extends StatelessWidget {
  final String imageUrl;
  final String prompt;

  const ImageCard({super.key, required this.imageUrl, required this.prompt});

  Future<void> _saveImage(BuildContext context) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));
      final Uint8List bytes = response.bodyBytes;

      final result = await ImageGallerySaverPlus.saveImage(bytes);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['isSuccess'] == true ? 'Image saved!' : 'Failed to save image')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error saving image')),
      );
    }
  }

  void _shareImage() async {
    await Share.share('Check this image: $imageUrl');
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Image.network(imageUrl),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(prompt),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                onPressed: () => _saveImage(context),
                icon: const Icon(Icons.save),
              ),
              IconButton(
                onPressed: _shareImage,
                icon: const Icon(Icons.share),
              ),
            ],
          )
        ],
      ),
    );
  }
}
