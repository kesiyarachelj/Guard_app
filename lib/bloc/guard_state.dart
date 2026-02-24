abstract class GuardState {}

class GuardInitial extends GuardState {}

class GuardLoading extends GuardState {}

class GuardSuccess extends GuardState {}

class GuardError extends GuardState {
  final String message;
  GuardError(this.message);
}