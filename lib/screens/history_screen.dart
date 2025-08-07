import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:impact_image_generate/models/image_history.dart';
import 'package:impact_image_generate/services/storage_service.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> saveImageFromUrl(BuildContext context, String imageUrl) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));

      if (response.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image expired. Cannot save.')),
        );
        return;
      }

      final Uint8List bytes = response.bodyBytes;
      final result = await ImageGallerySaverPlus.saveImage(bytes);
      final isSuccess = result['isSuccess'] == true;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isSuccess ? 'Image saved!' : 'Failed to save')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error saving image.')),
      );
    }
  }

  Future<void> shareImageUrl(BuildContext context, String imageUrl) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));

      if (response.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image expired. Cannot share.')),
        );
        return;
      }

      await Share.share('Check this image: $imageUrl');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error sharing image.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Image History')),
      body: FutureBuilder<List<ImageHistory>>(
        future: StorageService.getHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error loading history: ${snapshot.error}'),
            );
          }

          final history = snapshot.data;

          if (history == null || history.isEmpty) {
            return const Center(child: Text('No image history yet.'));
          }

          return ListView.builder(
            itemCount: history.length,
            itemBuilder: (context, index) {
              final item = history[index];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                color: isDark ? Colors.grey[900] : Colors.white,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(8),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      item.url,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.broken_image, size: 50, color: Colors.red);
                      },
                    ),
                  ),
                  title: Text(
                    item.prompt,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.save_alt),
                        tooltip: 'Save Image',
                        onPressed: () => saveImageFromUrl(context, item.url),
                      ),
                      IconButton(
                        icon: const Icon(Icons.share),
                        tooltip: 'Share Image',
                        onPressed: () => shareImageUrl(context, item.url),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
