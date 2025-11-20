import 'dart:math';

abstract class PromptRemoteDataSource {
  Future<String> generate(String prompt);
}

class PromptRemoteDataSourceImpl implements PromptRemoteDataSource {
  final Random _random = Random();

  @override
  Future<String> generate(String prompt) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Simulate 50% failure rate
    if (_random.nextBool()) {
      throw Exception('Failed to generate image. Please try again.');
    }

    // Generate random colors
    final bgColor = _generateRandomColor();
    final textColor = _generateRandomColor();

    // Return a dummy image URL with dynamic colors
    return 'https://placehold.co/600x400/$bgColor/$textColor/png?text=${Uri.encodeComponent(prompt)}';
  }

  String _generateRandomColor() {
    return _random
        .nextInt(0xFFFFFF)
        .toRadixString(16)
        .padLeft(6, '0')
        .toUpperCase();
  }
}
