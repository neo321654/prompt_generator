import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'data/services/mock_api_service.dart';
import 'logic/bloc/prompt_bloc.dart';
import 'presentation/router/app_router.dart';

void main() {
  runApp(const PromptGeneratorApp());
}

class PromptGeneratorApp extends StatelessWidget {
  const PromptGeneratorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (context) => MockApiService(),
      child: BlocProvider(
        create: (context) =>
            PromptBloc(apiService: context.read<MockApiService>()),
        child: MaterialApp.router(
          title: 'Prompt Generator',
          theme: AppTheme.darkTheme,
          routerConfig: appRouter,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
