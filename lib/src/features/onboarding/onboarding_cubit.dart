import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage/session_store.dart';

enum OnboardingStatus { unknown, notSeen, seen }

class OnboardingState extends Equatable {
  const OnboardingState({required this.status});

  const OnboardingState.unknown() : status = OnboardingStatus.unknown;

  final OnboardingStatus status;

  @override
  List<Object?> get props => [status];
}

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit({required SessionStore sessionStore})
    : _sessionStore = sessionStore,
      super(const OnboardingState.unknown());

  final SessionStore _sessionStore;

  Future<void> load() async {
    final hasSeen = await _sessionStore.hasSeenOnboarding();
    emit(
      OnboardingState(
        status: hasSeen ? OnboardingStatus.seen : OnboardingStatus.notSeen,
      ),
    );
  }

  Future<void> complete() async {
    await _sessionStore.markOnboardingSeen();
    emit(const OnboardingState(status: OnboardingStatus.seen));
  }
}
