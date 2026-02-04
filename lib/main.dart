import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/injection/injection_container.dart' as di;
import 'presentation/providers/wallpaper_provider.dart';
import 'presentation/providers/download_provider.dart';
import 'presentation/providers/cache_provider.dart';
import 'presentation/providers/batch_operations_provider.dart';
import 'presentation/screens/wallpaper_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize all dependencies
  await di.setupDependencies();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => di.getIt<WallpaperProvider>(),
        ),
        ChangeNotifierProvider(
          create: (_) => di.getIt<DownloadProvider>(),
        ),
        ChangeNotifierProvider(
          create: (_) => di.getIt<CacheProvider>(),
        ),
        ChangeNotifierProvider(
          create: (_) => di.getIt<BatchOperationsProvider>(),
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
