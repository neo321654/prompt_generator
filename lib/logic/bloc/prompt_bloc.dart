import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/error/failures.dart';
import '../../domain/repositories/prompt_repository.dart';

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
  final Failure failure;

  const PromptFailure({required this.failure, super.prompt});

  @override
  List<Object> get props => [failure, prompt];
}

// Bloc
class PromptBloc extends Bloc<PromptEvent, PromptState> {
  final PromptRepository _repository;

  PromptBloc({required PromptRepository repository})
      : _repository = repository,
        super(const PromptInitial()) {
    on<PromptEntered>(_onPromptEntered);
    on<GeneratePressed>(_onGeneratePressed);
    on<ResetRequested>(_onResetRequested);
    on<RetryRequested>(_onRetryRequested);
  }

  void _onPromptEntered(PromptEntered event, Emitter<PromptState> emit) {
    emit(PromptInitial(prompt: event.prompt));
  }

  Future<void> _onGeneratePressed(
    GeneratePressed event,
    Emitter<PromptState> emit,
  ) async {
    if (state.prompt.isEmpty) return;

    emit(PromptLoading(prompt: state.prompt));

    final result = await _repository.generate(state.prompt);

    result.fold(
      (failure) => emit(PromptFailure(failure: failure, prompt: state.prompt)),
      (imageUrl) => emit(PromptSuccess(imageUrl: imageUrl, prompt: state.prompt)),
    );
  }

  void _onResetRequested(ResetRequested event, Emitter<PromptState> emit) {
    // Return to initial state but keep the prompt text for user convenience
    emit(PromptInitial(prompt: state.prompt));
  }

  Future<void> _onRetryRequested(
    RetryRequested event,
    Emitter<PromptState> emit,
  ) async {
    // Re-trigger the generation process
    add(const GeneratePressed());
  }
}
