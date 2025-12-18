import 'package:get_it/get_it.dart';
import '../services/attendance_service.dart';

final getIt = GetIt.instance;

void setupLocator() {
  // On enregistre AttendanceService comme un Singleton (Lazy = créé à la première utilisation)
  getIt.registerLazySingleton<AttendanceService>(() => AttendanceService());
}
