import 'dart:math';

class MockApiService {
  final Random _random = Random();

  Future<String> generate(String prompt) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 3));

    // Simulate 50% failure rate
    if (_random.nextBool()) {
      throw Exception('Failed to generate image. Please try again.');
    }

    // Return a dummy image URL
    // Using a placeholder image service that returns an image based on text
    // This makes it dynamic and related to the prompt (visually at least)
    return 'https://placehold.co/600x400/png?text=${Uri.encodeComponent(prompt)}';
  }
}
