abstract class GuardEvent {}

class SaveProfile extends GuardEvent {
  final String name;
  SaveProfile(this.name);
}

class ToggleOnline extends GuardEvent {
  final bool isOnline;
  ToggleOnline(this.isOnline);
}