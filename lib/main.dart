import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/prompt_remote_data_source.dart';
import 'data/repositories/prompt_repository_impl.dart';
import 'domain/repositories/prompt_repository.dart';
import 'logic/bloc/prompt_bloc.dart';
import 'presentation/router/app_router.dart';

void main() {
  runApp(const PromptGeneratorApp());
}

class PromptGeneratorApp extends StatelessWidget {
  const PromptGeneratorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<PromptRemoteDataSource>(
          create: (context) => PromptRemoteDataSourceImpl(),
        ),
        RepositoryProvider<PromptRepository>(
          create: (context) => PromptRepositoryImpl(
            remoteDataSource: context.read<PromptRemoteDataSource>(),
          ),
        ),
      ],
      child: BlocProvider(
        create: (context) =>
            PromptBloc(repository: context.read<PromptRepository>()),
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
