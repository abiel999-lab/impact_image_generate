class ImageHistory {
  final String prompt;
  final String url;

  const ImageHistory({required this.prompt, required this.url});

  factory ImageHistory.fromJson(Map<String, dynamic> json) {
    return ImageHistory(
      prompt: json['prompt'] as String? ?? '',
      url: json['url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'prompt': prompt,
      'url': url,
    };
  }
}
