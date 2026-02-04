import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'data/data_sources/wallpaper_remote_data_source.dart';
import 'data/repositories/wallpaper_repository_impl.dart';
import 'domain/use_cases/get_wallpapers.dart';
import 'core/services/download_service.dart';
import 'core/services/image_cache_service.dart';
import 'core/services/image_compression_service.dart';
import 'presentation/providers/wallpaper_provider.dart';
import 'presentation/providers/download_provider.dart';
import 'presentation/providers/cache_provider.dart';
import 'presentation/providers/batch_operations_provider.dart';
import 'presentation/screens/wallpaper_list_screen.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ),
  );
  final notificationsPlugin = FlutterLocalNotificationsPlugin();
  
  // Initialize services
  final imageCompressionService = ImageCompressionService();
  final downloadService = DownloadService(dio, notificationsPlugin, imageCompressionService);
  
  final imageCacheService = ImageCacheService();
  await imageCacheService.initialize();
  
  try {
    await downloadService.initializeNotifications();
  } catch (e) {
  }

  final remoteDataSource = WallpaperRemoteDataSourceImpl(dio);
  final repository = WallpaperRepositoryImpl(remoteDataSource);
  final getWallpapers = GetWallpapers(repository);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WallpaperProvider(getWallpapers, imageCacheService),
        ),
        ChangeNotifierProvider(
          create: (_) => DownloadProvider(downloadService),
        ),
        ChangeNotifierProvider(
          create: (_) => CacheProvider(imageCacheService),
        ),
        ChangeNotifierProvider(
          create: (_) => BatchOperationsProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Comic Hero Wallpapers',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const WallpaperListScreen(),
    );
  }
}
