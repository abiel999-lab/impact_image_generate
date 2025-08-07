import 'package:flutter/material.dart';
import 'package:impact_image_generate/services/openai_service.dart';
import 'package:impact_image_generate/services/storage_service.dart';
import 'package:impact_image_generate/screens/history_screen.dart';
import 'package:impact_image_generate/widgets/image_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final promptController = TextEditingController();
  String? imageUrl;
  bool isLoading = false;

  final List<String> sizes = [
    '1024x1024',
    '1024x1792',
    '1792x1024',
  ];
  String selectedSize = '1024x1024';

  Future<void> generate() async {
    final prompt = promptController.text.trim();
    if (prompt.isEmpty) return;

    setState(() => isLoading = true);

    final url = await OpenAIService.generateImage(prompt, selectedSize);
    if (url != null) {
      await StorageService.saveHistory(prompt, url);
      setState(() {
        imageUrl = url;
      });
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Impact Image Generate'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: promptController,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: const InputDecoration(
                labelText: 'Enter your prompt',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Resolution:'),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: selectedSize,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedSize = value;
                      });
                    }
                  },
                  items: sizes.map((size) {
                    return DropdownMenuItem(
                      value: size,
                      child: Text(size),
                    );
                  }).toList(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: isLoading ? null : generate,
              icon: const Icon(Icons.image),
              label: const Text("Generate Image"),
            ),
            const SizedBox(height: 20),
            if (isLoading)
              const CircularProgressIndicator()
            else if (imageUrl != null)
              ImageCard(
                imageUrl: imageUrl!,
                prompt: promptController.text,
              ),
            const Spacer(),
            const Text(
              'Powered by ChatGPT',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
