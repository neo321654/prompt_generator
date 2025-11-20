import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../logic/bloc/prompt_bloc.dart';

class PromptScreen extends StatefulWidget {
  const PromptScreen({super.key});

  @override
  State<PromptScreen> createState() => _PromptScreenState();
}

class _PromptScreenState extends State<PromptScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    context.read<PromptBloc>().add(PromptEntered(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: BlocConsumer<PromptBloc, PromptState>(
            listener: (context, state) {
              if (state is PromptLoading) {
                context.go('/result');
              }
            },
            builder: (context, state) {
              // If we return from result screen, we might want to restore text
              if (_controller.text != state.prompt && state.prompt.isNotEmpty) {
                _controller.text = state.prompt;
                _controller.selection = TextSelection.fromPosition(
                  TextPosition(offset: _controller.text.length),
                );
              }

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Create Magic',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Gap(8),
                  Text(
                    'Turn your words into images',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const Gap(48),
                  TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Describe what you want to see...',
                      contentPadding: EdgeInsets.all(20),
                    ),
                    maxLines: 3,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Gap(24),
                  ElevatedButton(
                    onPressed: state.prompt.trim().isNotEmpty
                        ? () {
                            context.read<PromptBloc>().add(
                              const GeneratePressed(),
                            );
                          }
                        : null,
                    child: const Text('Generate'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
