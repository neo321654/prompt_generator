import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/error/failures.dart';
import '../../logic/bloc/prompt_bloc.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: BlocBuilder<PromptBloc, PromptState>(
            builder: (context, state) {
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: switch (state) {
                  PromptLoading() => const _LoadingView(key: ValueKey('loading')),
                  PromptSuccess() => _SuccessView(key: ValueKey('success'), state: state),
                  PromptFailure() => _FailureView(key: ValueKey('failure'), state: state),
                  _ => const Center(
                      key: ValueKey('error'),
                      child: Text('Something went wrong'),
                    ),
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Shimmer.fromColors(
          baseColor: Colors.grey[800]!,
          highlightColor: Colors.grey[700]!,
          child: Container(
            width: double.infinity,
            height: 300,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        const Gap(24),
        const Text('Dreaming up your image...'),
      ],
    );
  }
}

class _SuccessView extends StatefulWidget {
  final PromptSuccess state;
  const _SuccessView({super.key, required this.state});

  @override
  State<_SuccessView> createState() => _SuccessViewState();
}

class _SuccessViewState extends State<_SuccessView> with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  late final List<Animation<double>> _buttonAnimations;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    );
    _buttonAnimations = [
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
      ),
    ];

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    widget.state.imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.broken_image,
                      size: 50,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const Gap(24),
        _AnimatedSlideFade(
          animation: _buttonAnimations[0],
          child: ElevatedButton(
            onPressed: () {
              context.read<PromptBloc>().add(const GeneratePressed());
            },
            child: const Text('Try another'),
          ),
        ),
        const Gap(16),
        _AnimatedSlideFade(
          animation: _buttonAnimations[1],
          child: OutlinedButton(
            onPressed: () {
              context.read<PromptBloc>().add(const ResetRequested());
              context.go('/');
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Colors.grey),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              foregroundColor: Colors.white,
            ),
            child: const Text('New prompt'),
          ),
        ),
      ],
    );
  }
}

class _FailureView extends StatefulWidget {
  final PromptFailure state;
  const _FailureView({super.key, required this.state});

  @override
  State<_FailureView> createState() => _FailureViewState();
}

class _FailureViewState extends State<_FailureView> with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animations = List.generate(
      4,
      (index) => CurvedAnimation(
        parent: _animationController,
        curve: Interval(0.1 * index, 0.6 + 0.1 * index, curve: Curves.easeOut),
      ),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final failure = widget.state.failure;
    String errorMessage = 'An unexpected error occurred.';
    if (failure is ServerFailure) {
      errorMessage = failure.message;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _AnimatedSlideFade(
            animation: _animations[0],
            child: const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
          ),
          const Gap(16),
          _AnimatedSlideFade(
            animation: _animations[1],
            child: Text('Oops!', style: Theme.of(context).textTheme.headlineMedium),
          ),
          const Gap(8),
          _AnimatedSlideFade(
            animation: _animations[2],
            child: Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const Gap(32),
          _AnimatedSlideFade(
            animation: _animations[3],
            child: ElevatedButton(
              onPressed: () {
                context.read<PromptBloc>().add(const RetryRequested());
              },
              child: const Text('Retry'),
            ),
          ),
        ],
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
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}
