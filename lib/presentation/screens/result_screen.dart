import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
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
              if (state is PromptLoading) {
                return _buildLoading(context);
              } else if (state is PromptSuccess) {
                return _buildSuccess(context, state);
              } else if (state is PromptFailure) {
                return _buildFailure(context, state);
              } else {
                // Should not happen usually if navigated correctly, but handle gracefully
                return const Center(child: Text('Something went wrong'));
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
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

  Widget _buildSuccess(BuildContext context, PromptSuccess state) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                state.imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(child: CircularProgressIndicator());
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
        const Gap(24),
        ElevatedButton(
          onPressed: () {
            context.read<PromptBloc>().add(const GeneratePressed());
          },
          child: const Text('Try another'),
        ),
        const Gap(16),
        OutlinedButton(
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
      ],
    );
  }

  Widget _buildFailure(BuildContext context, PromptFailure state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
          const Gap(16),
          Text('Oops!', style: Theme.of(context).textTheme.headlineMedium),
          const Gap(8),
          Text(
            state.error,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const Gap(32),
          ElevatedButton(
            onPressed: () {
              context.read<PromptBloc>().add(const RetryRequested());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
