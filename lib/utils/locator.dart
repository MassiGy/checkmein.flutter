import 'package:get_it/get_it.dart';
import '../services/attendance_service.dart';

final getIt = GetIt.instance;

void setupLocator() {
  // We register a single instance of AttendanceService as a singleton, this is done
  // lazily, meaning that the creation of this singleton is only initiated upon the
  // first use, then afterwards, we can use getIt to fetch this singleton and retreive
  // the service methods and state like the students queue to push new records on to it.
  getIt.registerLazySingleton<AttendanceService>(() => AttendanceService());
}
