import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/wallpaper.dart';
import '../providers/download_provider.dart';
import '../providers/cache_provider.dart';

class WallpaperDetailScreen extends StatelessWidget {
  final Wallpaper wallpaper;

  const WallpaperDetailScreen({super.key, required this.wallpaper});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Consumer<DownloadProvider>(
            builder: (context, downloadProvider, child) {
              final downloadProgress = downloadProvider.getDownloadProgress(wallpaper.id);
              final isDownloading = downloadProgress?.isDownloading ?? false;
              final isComplete = downloadProgress?.isComplete ?? false;

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: isDownloading
                    ? Padding(
                        key: const ValueKey('loading'),
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            value: downloadProgress?.percentage,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : isComplete
                        ? IconButton(
                            key: const ValueKey('complete'),
                            icon: const Icon(Icons.check_circle, color: Colors.green),
                            onPressed: () {},
                          )
                        : IconButton(
                            key: const ValueKey('download'),
                            icon: const Icon(Icons.download),
                            onPressed: () async {
                              final settings = await showDialog<CompressionSettings>(
                                context: context,
                                builder: (context) => const CompressionDialog(),
                              );
                              
                              final timestamp = DateTime.now().millisecondsSinceEpoch;
                              final fileName = 'Wallpaper_${wallpaper.id}_$timestamp.jpg';
                              
                              downloadProvider.downloadWallpaper(
                                id: wallpaper.id,
                                url: wallpaper.fullImageUrl,
                                fileName: fileName,
                                compress: settings?.compress ?? true,
                                quality: settings?.quality ?? 85,
                              );
                            },
                          ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: Hero(
            tag: 'wallpaper_${wallpaper.id}',
            child: Consumer<CacheProvider>(
              builder: (context, cacheProvider, child) {
                return CachedNetworkImage(
                  imageUrl: wallpaper.fullImageUrl,
                  fit: BoxFit.contain,
                  cacheManager: cacheProvider.cacheService.cacheManager,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  ),
                  errorWidget: (context, url, error) => const Center(
                    child: Icon(
                      Icons.error,
                      color: Colors.white,
                      size: 64,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black87,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              wallpaper.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              wallpaper.hero,
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Photos provided by ',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                  },
                  child: Text(
                    'Pexels',
                    style: TextStyle(
                      color: Colors.blue[300],
                      fontSize: 12,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CompressionSettings {
  final bool compress;
  final int quality;

  CompressionSettings({
    required this.compress,
    required this.quality,
  });
}

class CompressionDialog extends StatefulWidget {
  const CompressionDialog({super.key});

  @override
  State<CompressionDialog> createState() => _CompressionDialogState();
}

class _CompressionDialogState extends State<CompressionDialog> {
  bool _compress = true;
  double _quality = 85.0;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.grey[900],
      title: const Text(
        'Download Options',
        style: TextStyle(color: Colors.white),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Checkbox(
                value: _compress,
                onChanged: (value) {
                  setState(() {
                    _compress = value ?? true;
                  });
                },
                activeColor: Colors.blue,
              ),
              const Expanded(
                child: Text(
                  'Compress image (saves storage)',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          if (_compress) ...[
            const SizedBox(height: 16),
            Text(
              'Quality: ${_quality.toInt()}%',
              style: const TextStyle(color: Colors.white),
            ),
            Slider(
              value: _quality,
              min: 50,
              max: 100,
              divisions: 10,
              activeColor: Colors.blue,
              onChanged: (value) {
                setState(() {
                  _quality = value;
                });
              },
            ),
            const Text(
              'Higher quality = larger file size',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(
              context,
              CompressionSettings(
                compress: _compress,
                quality: _quality.toInt(),
              ),
            );
          },
          child: const Text('Download'),
        ),
      ],
    );
  }
}

