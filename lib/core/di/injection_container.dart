import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/sign_in_with_email.dart';
import '../../features/auth/domain/usecases/sign_in_with_google.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/sign_up_with_email.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/duas/data/datasources/duas_local_datasource.dart';
import '../../features/duas/data/repositories/duas_repository_impl.dart';
import '../../features/duas/domain/repositories/duas_repository.dart';
import '../../features/duas/domain/usecases/get_duas.dart';
import '../../features/duas/presentation/cubit/duas_cubit.dart';
import '../../features/prayer_times/data/datasources/location_datasource.dart';
import '../../features/prayer_times/data/repositories/prayer_times_repository_impl.dart';
import '../../features/prayer_times/domain/repositories/prayer_times_repository.dart';
import '../../features/prayer_times/domain/usecases/get_prayer_times.dart';
import '../../features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import '../../features/prayer_tracker/data/datasources/prayer_tracker_remote_datasource.dart';
import '../../features/prayer_tracker/data/repositories/prayer_tracker_repository_impl.dart';
import '../../features/prayer_tracker/domain/repositories/prayer_tracker_repository.dart';
import '../../features/prayer_tracker/domain/usecases/get_prayer_records.dart';
import '../../features/prayer_tracker/domain/usecases/mark_prayer_completed.dart';
import '../../features/prayer_tracker/presentation/cubit/prayer_tracker_cubit.dart';
import '../../features/qibla/data/repositories/qibla_repository_impl.dart';
import '../../features/qibla/domain/repositories/qibla_repository.dart';
import '../../features/qibla/domain/usecases/get_qibla_direction.dart';
import '../../features/qibla/presentation/cubit/qibla_cubit.dart';
import '../../features/quran/data/datasources/quran_remote_datasource.dart';
import '../../features/quran/data/repositories/quran_repository_impl.dart';
import '../../features/quran/domain/repositories/quran_repository.dart';
import '../../features/quran/domain/usecases/get_surah_ayahs.dart';
import '../../features/quran/domain/usecases/get_surahs.dart';
import '../../features/quran/presentation/cubit/quran_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ─── SharedPreferences (async) ────────────────────────────────────────────
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  // ─── Blocs / Cubits ───────────────────────────────────────────────────────
  sl.registerFactory(() => SettingsCubit(prefs: sl()));

  sl.registerFactory(() => AuthBloc(
        signInWithEmail: sl(),
        signInWithGoogle: sl(),
        signUpWithEmail: sl(),
        signOut: sl(),
        authRepository: sl(),
      ));

  sl.registerFactory(() => PrayerTimesCubit(getPrayerTimes: sl()));

  sl.registerFactory(() => PrayerTrackerCubit(
        getPrayerRecords: sl(),
        markPrayerCompleted: sl(),
      ));

  sl.registerFactory(() => QiblaCubit(getQiblaDirection: sl()));

  sl.registerFactory(() => DuasCubit(getDuas: sl(), repository: sl()));

  sl.registerFactory(() => QuranCubit(getSurahs: sl(), getSurahAyahs: sl()));

  // ─── Use Cases ────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => SignInWithEmail(sl()));
  sl.registerLazySingleton(() => SignInWithGoogle(sl()));
  sl.registerLazySingleton(() => SignUpWithEmail(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => GetPrayerTimes(sl()));
  sl.registerLazySingleton(() => GetPrayerRecords(sl()));
  sl.registerLazySingleton(() => MarkPrayerCompleted(sl()));
  sl.registerLazySingleton(() => GetQiblaDirection(sl()));
  sl.registerLazySingleton(() => GetDuas(sl()));
  sl.registerLazySingleton(() => GetSurahs(sl()));
  sl.registerLazySingleton(() => GetSurahAyahs(sl()));

  // ─── Repositories ─────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<PrayerTimesRepository>(
    () => PrayerTimesRepositoryImpl(locationDataSource: sl()),
  );
  sl.registerLazySingleton<PrayerTrackerRepository>(
    () => PrayerTrackerRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<QiblaRepository>(
    () => QiblaRepositoryImpl(locationDataSource: sl()),
  );
  sl.registerLazySingleton<DuasRepository>(
    () => DuasRepositoryImpl(localDataSource: sl()),
  );
  sl.registerLazySingleton<QuranRepository>(
    () => QuranRepositoryImpl(remoteDataSource: sl()),
  );

  // ─── Data Sources ─────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(firebaseAuth: sl(), googleSignIn: sl()),
  );
  sl.registerLazySingleton<LocationDataSource>(() => LocationDataSourceImpl());
  sl.registerLazySingleton<PrayerTrackerRemoteDataSource>(
    () => PrayerTrackerRemoteDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<DuasLocalDataSource>(() => DuasLocalDataSourceImpl());
  sl.registerLazySingleton<QuranRemoteDataSource>(() => QuranRemoteDataSourceImpl());

  // ─── External ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => GoogleSignIn(scopes: ['email']));
}
