import 'package:flutter_bloc/flutter_bloc.dart';
import 'guard_event.dart';
import 'guard_state.dart';
import '../repository/guard_repository.dart';
import '../services/location_service.dart';

class GuardBloc extends Bloc<GuardEvent, GuardState> {
  final GuardRepository repository;

  GuardBloc(this.repository) : super(GuardInitial()) {

    // 🔹 Save Profile
    on<SaveProfile>((event, emit) async {
      emit(GuardLoading());
      try {
        await repository.saveProfile(event.name);
        emit(GuardSuccess());
      } catch (e) {
        emit(GuardError(e.toString()));
      }
    });

    // 🔹 Toggle Online
    on<ToggleOnline>((event, emit) async {
      emit(GuardLoading());
      try {
        await repository.updateOnlineStatus(event.isOnline);

        if (event.isOnline) {
          // Start location tracking
          LocationService.getPositionStream().listen((position) {
            LocationService.updateLocation(position);
          });
        }

        emit(GuardSuccess());
      } catch (e) {
        emit(GuardError(e.toString()));
      }
    });
  }
}