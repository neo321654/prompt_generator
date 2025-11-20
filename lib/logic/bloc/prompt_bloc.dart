import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/mock_api_service.dart';

// Events
abstract class PromptEvent extends Equatable {
  const PromptEvent();

  @override
  List<Object> get props => [];
}

class PromptEntered extends PromptEvent {
  final String prompt;
  const PromptEntered(this.prompt);

  @override
  List<Object> get props => [prompt];
}

class GeneratePressed extends PromptEvent {
  const GeneratePressed();
}

class ResetRequested extends PromptEvent {
  const ResetRequested();
}

class RetryRequested extends PromptEvent {
  const RetryRequested();
}

// States
abstract class PromptState extends Equatable {
  final String prompt;

  const PromptState({this.prompt = ''});

  @override
  List<Object> get props => [prompt];
}

class PromptInitial extends PromptState {
  const PromptInitial({super.prompt});
}

class PromptLoading extends PromptState {
  const PromptLoading({super.prompt});
}

class PromptSuccess extends PromptState {
  final String imageUrl;

  const PromptSuccess({required this.imageUrl, super.prompt});

  @override
  List<Object> get props => [imageUrl, prompt];
}

class PromptFailure extends PromptState {
  final String error;

  const PromptFailure({required this.error, super.prompt});

  @override
  List<Object> get props => [error, prompt];
}

// Bloc
class PromptBloc extends Bloc<PromptEvent, PromptState> {
  final MockApiService _apiService;

  PromptBloc({required MockApiService apiService})
    : _apiService = apiService,
      super(const PromptInitial()) {
    on<PromptEntered>(_onPromptEntered);
    on<GeneratePressed>(_onGeneratePressed);
    on<ResetRequested>(_onResetRequested);
    on<RetryRequested>(_onRetryRequested);
  }

  void _onPromptEntered(PromptEntered event, Emitter<PromptState> emit) {
    // Only update prompt if we are in Initial or Failure state (or Success if we allow editing there, but requirement says "New prompt" returns to screen 1)
    // Actually, the prompt is entered on Screen 1.
    if (state is PromptInitial) {
      emit(PromptInitial(prompt: event.prompt));
    }
  }

  Future<void> _onGeneratePressed(
    GeneratePressed event,
    Emitter<PromptState> emit,
  ) async {
    if (state.prompt.isEmpty) return;

    emit(PromptLoading(prompt: state.prompt));

    try {
      final imageUrl = await _apiService.generate(state.prompt);
      emit(PromptSuccess(imageUrl: imageUrl, prompt: state.prompt));
    } catch (e) {
      emit(
        PromptFailure(
          error: e.toString().replaceAll('Exception: ', ''),
          prompt: state.prompt,
        ),
      );
    }
  }

  void _onResetRequested(ResetRequested event, Emitter<PromptState> emit) {
    // Return to initial state with the same prompt
    emit(PromptInitial(prompt: state.prompt));
  }

  Future<void> _onRetryRequested(
    RetryRequested event,
    Emitter<PromptState> emit,
  ) async {
    add(const GeneratePressed());
  }
}
