import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'image_compression_service.dart';
import '../errors/exceptions.dart';
import '../errors/error_mapper.dart';


class DownloadService {
  final Dio dio;
  final FlutterLocalNotificationsPlugin notificationsPlugin;

  DownloadService(this.dio, this.notificationsPlugin);

  Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      if (await Permission.photos.isGranted || 
          await Permission.videos.isGranted ||
          await Permission.audio.isGranted) {
        return true;
      }
      
      final photosStatus = await Permission.photos.request();
      final videosStatus = await Permission.videos.request();
      final audioStatus = await Permission.audio.request();
      
      if (photosStatus.isGranted || videosStatus.isGranted || audioStatus.isGranted) {
        return true;
      }
      
      final storageStatus = await Permission.storage.request();
      if (storageStatus.isGranted) {
        return true;
      }
      
      if (await Permission.storage.isPermanentlyDenied ||
          await Permission.photos.isPermanentlyDenied) {
        await openAppSettings();
        throw PermissionException(
          'Storage permission is required to download files. Please grant permission in settings.',
          code: 'PERMISSION_DENIED',
        );
      }
      throw PermissionException(
        'Storage permission denied',
        code: 'PERMISSION_DENIED',
      );
    }
    return true;
  }

  Future<String> downloadWallpaper(
    String url,
    String fileName,
    Function(int received, int total)? onProgress, {
    bool compress = true,
    int quality = 85,
    int? maxWidth,
    int? maxHeight,
  }) async {
    try {
      await requestStoragePermission();

      Directory directory;
      if (Platform.isAndroid) {
        try {
          directory = Directory('/storage/emulated/0/Download');
          if (!await directory.exists()) {
            try {
              await directory.create(recursive: true);
            } catch (e) {
              final externalDir = await getExternalStorageDirectory();
              if (externalDir != null) {
                directory = Directory('${externalDir.parent.path}/Download');
                if (!await directory.exists()) {
                  await directory.create(recursive: true);
                }
              } else {
                throw StorageException(
                  'Cannot access storage directory',
                  code: 'STORAGE_ACCESS_ERROR',
                  originalError: e,
                );
              }
            }
          }
        } catch (e) {
          final externalDir = await getExternalStorageDirectory();
          if (externalDir != null) {
            directory = Directory('${externalDir.parent.path}/Download');
            if (!await directory.exists()) {
              await directory.create(recursive: true);
            }
          } else {
            throw StorageException(
              'Cannot access storage directory',
              code: 'STORAGE_ACCESS_ERROR',
              originalError: e,
            );
          }
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      final tempPath = '${directory.path}/temp_$fileName';
      final finalPath = '${directory.path}/$fileName';
      
      debugPrint('Downloading to: $tempPath');

      try {
        await dio.download(
          url,
          tempPath,
          onReceiveProgress: (received, total) {
            if (onProgress != null) {
              onProgress(received, total);
            }
          },
        );
      } on DioException catch (e) {
        throw ErrorMapper.mapDioException(e);
      }

      if (compress) {
        debugPrint('Starting image compression in isolate...');
        
        final compressedPath = await ImageCompressionService.compressImage(
          imagePath: tempPath,
          outputPath: finalPath,
          quality: quality,
          maxWidth: maxWidth ?? 1920,
          maxHeight: maxHeight ?? 2560,
        );
        
        if (compressedPath != null) {
          try {
            File(tempPath).deleteSync();
            debugPrint('Compression completed. Saved to: $compressedPath');
            return compressedPath;
          } catch (e) {
            debugPrint('Error deleting temp file: $e');
            return compressedPath;
          }
        } else {
          debugPrint('Compression failed, using original file');
          File(tempPath).renameSync(finalPath);
          return finalPath;
        }
      } else {
        File(tempPath).renameSync(finalPath);
        return finalPath;
      }
    } on AppException {
      rethrow;
    } catch (e) {
      debugPrint('Download error: $e');
      throw StorageException(
        'Failed to download file: ${e.toString()}',
        code: 'DOWNLOAD_ERROR',
        originalError: e,
      );
    }
  }

  Future<void> showDownloadNotification({
    required int notificationId,
    required String title,
    required int progress,
    required int maxProgress,
    bool isComplete = false,
    String? filePath,
  }) async {
    try {
      debugPrint('Showing notification: id=$notificationId, complete=$isComplete, progress=$progress/$maxProgress');
      
      if (isComplete) {
        final androidDetails = AndroidNotificationDetails(
          'download_channel',
          'Downloads',
          channelDescription: 'Download progress notifications',
          importance: Importance.high,
          priority: Priority.high,
          showProgress: false,
          enableVibration: true,
          autoCancel: true,
          ongoing: false,
          channelShowBadge: true,
        );

        final notificationDetails = NotificationDetails(android: androidDetails);

        await notificationsPlugin.show(
          notificationId,
          'Download Complete',
          '$title downloaded successfully',
          notificationDetails,
        );
        debugPrint('Success notification shown');
      } else {
        final percentage = maxProgress > 0 ? (progress / maxProgress * 100).toInt() : 0;
        
        final androidDetails = AndroidNotificationDetails(
          'download_channel',
          'Downloads',
          channelDescription: 'Download progress notifications',
          importance: Importance.high,
          priority: Priority.high,
          onlyAlertOnce: false,
          showProgress: true,
          maxProgress: maxProgress,
          progress: progress,
          ongoing: true,
          autoCancel: false,
          channelShowBadge: true,
        );

        final notificationDetails = NotificationDetails(android: androidDetails);

        await notificationsPlugin.show(
          notificationId,
          'Downloading...',
          '$title - $percentage%',
          notificationDetails,
        );
        debugPrint('Progress notification shown: $percentage%');
      }
    } catch (e, stackTrace) {
      debugPrint('Error showing notification: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  Future<bool> requestNotificationPermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.notification.request();
      debugPrint('Notification permission status: $status');
      return status.isGranted;
    }
    return true;
  }

  Future<void> initializeNotifications() async {
    try {
      if (Platform.isAndroid) {
        final hasPermission = await requestNotificationPermission();
        if (!hasPermission) {
          debugPrint('Notification permission not granted');
        }
      }

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);

      final initialized = await notificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (details) {},
      ) ?? false;

      debugPrint('Notification plugin initialized: $initialized');

      if (!initialized) {
        debugPrint('Failed to initialize notification plugin');
        return;
      }

      if (Platform.isAndroid) {
        const androidChannel = AndroidNotificationChannel(
          'download_channel',
          'Downloads',
          description: 'Download progress notifications',
          importance: Importance.high,
          playSound: false,
          enableVibration: false,
          showBadge: true,
        );

        final androidImplementation = notificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();

        await androidImplementation?.createNotificationChannel(androidChannel);
        debugPrint('Notification channel created');
      }
    } catch (e) {
      debugPrint('Error initializing notifications: $e');
    }
  }
}

