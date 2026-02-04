import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../data/data_sources/pexels_api_client.dart';
import '../../data/data_sources/wallpaper_remote_data_source.dart';
import '../../data/repositories/wallpaper_repository_impl.dart';
import '../../domain/repositories/wallpaper_repository.dart';
import '../../domain/use_cases/get_wallpapers.dart';
import '../../core/services/download_service.dart';
import '../../core/services/image_cache_service.dart';
import '../../core/interceptors/auth_interceptor.dart';
import '../../core/interceptors/error_interceptor.dart';
import '../../presentation/providers/wallpaper_provider.dart';
import '../../presentation/providers/download_provider.dart';
import '../../presentation/providers/cache_provider.dart';
import '../../presentation/providers/batch_operations_provider.dart';

final getIt = GetIt.instance;

/// Initialize all dependencies
Future<void> setupDependencies() async {
  // Get Pexels API key
  const pexelsApiKey = String.fromEnvironment(
    'PEXELS_API_KEY',
    defaultValue: 'JxZosWM27SCWsznjz5N5Ony6fN8GIAviyBF0SSY9OQN7hKxuTiPMhCtV',
  );

  // ==================== Dio Instances ====================
  
  // Dio instance for Pexels API with auth and error interceptors
  getIt.registerLazySingleton<Dio>(
    () {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
        ),
      );
      dio.interceptors.addAll([
        AuthInterceptor(pexelsApiKey),
        ErrorInterceptor(),
      ]);
      return dio;
    },
    instanceName: 'pexelsDio',
  );

  // Dio instance for downloads (without auth interceptor)
  getIt.registerLazySingleton<Dio>(
    () => Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
      ),
    ),
    instanceName: 'downloadDio',
  );

  // ==================== Interceptors ====================
  
  getIt.registerLazySingleton<AuthInterceptor>(
    () => AuthInterceptor(pexelsApiKey),
  );

  // ==================== Retrofit API Client ====================
  
  getIt.registerLazySingleton<PexelsApiClient>(
    () => PexelsApiClient(
      getIt<Dio>(instanceName: 'pexelsDio'),
    ),
  );

  // ==================== Data Sources ====================
  
  getIt.registerLazySingleton<WallpaperRemoteDataSource>(
    () => WallpaperRemoteDataSourceImpl(
      getIt<PexelsApiClient>(),
    ),
  );

  // ==================== Repositories ====================
  
  getIt.registerLazySingleton<WallpaperRepository>(
    () => WallpaperRepositoryImpl(
      getIt<WallpaperRemoteDataSource>(),
    ),
  );

  // ==================== Use Cases ====================
  
  getIt.registerLazySingleton<GetWallpapers>(
    () => GetWallpapers(
      getIt<WallpaperRepository>(),
    ),
  );

  // ==================== Services ====================
  
  // Flutter Local Notifications Plugin
  getIt.registerLazySingleton<FlutterLocalNotificationsPlugin>(
    () => FlutterLocalNotificationsPlugin(),
  );

  // Download Service
  getIt.registerLazySingleton<DownloadService>(
    () => DownloadService(
      getIt<Dio>(instanceName: 'downloadDio'),
      getIt<FlutterLocalNotificationsPlugin>(),
    ),
  );

  // Image Cache Service
  getIt.registerLazySingleton<ImageCacheService>(
    () => ImageCacheService(),
  );

  // ==================== Providers ====================
  
  getIt.registerFactory<WallpaperProvider>(
    () => WallpaperProvider(
      getIt<GetWallpapers>(),
    ),
  );

  getIt.registerFactory<DownloadProvider>(
    () => DownloadProvider(
      getIt<DownloadService>(),
    ),
  );

  getIt.registerFactory<CacheProvider>(
    () => CacheProvider(
      getIt<ImageCacheService>(),
    ),
  );

  getIt.registerFactory<BatchOperationsProvider>(
    () => BatchOperationsProvider(),
  );

  // ==================== Initialize Services ====================
  
  // Initialize Image Cache Service
  await getIt<ImageCacheService>().initialize();

  // Initialize Download Service notifications
  try {
    await getIt<DownloadService>().initializeNotifications();
  } catch (e) {
    // Handle error silently
  }
}

