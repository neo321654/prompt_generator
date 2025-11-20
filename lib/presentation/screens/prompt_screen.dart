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

class _PromptScreenState extends State<PromptScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  late AnimationController _animationController;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _animations = List.generate(
      4,
      (index) => CurvedAnimation(
        parent: _animationController,
        curve: Interval(
          0.1 * index,
          0.5 + 0.1 * index,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _animationController.dispose();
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
              if (_controller.text != state.prompt &&
                  (state is PromptInitial || state is PromptFailure)) {
                _controller.text = state.prompt;
                _controller.selection = TextSelection.fromPosition(
                  TextPosition(offset: _controller.text.length),
                );
              }

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AnimatedSlideFade(
                    animation: _animations[0],
                    child: Text(
                      'Create Magic',
                      style:
                          Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const Gap(8),
                  _AnimatedSlideFade(
                    animation: _animations[1],
                    child: Text(
                      'Turn your words into images',
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const Gap(48),
                  _AnimatedSlideFade(
                    animation: _animations[2],
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Describe what you want to see...',
                        contentPadding: EdgeInsets.all(20),
                      ),
                      maxLines: 3,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const Gap(24),
                  _AnimatedSlideFade(
                    animation: _animations[3],
                    child: ElevatedButton(
                      onPressed: state.prompt.trim().isNotEmpty
                          ? () {
                              context
                                  .read<PromptBloc>()
                                  .add(const GeneratePressed());
                            }
                          : null,
                      child: const Text('Generate'),
                    ),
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

class _AnimatedSlideFade extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;

  const _AnimatedSlideFade({required this.animation, required this.child});

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}
