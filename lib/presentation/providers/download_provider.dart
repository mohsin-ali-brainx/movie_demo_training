import 'package:flutter/foundation.dart';
import '../../core/services/download_service.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/error_messages.dart';

class DownloadProvider with ChangeNotifier {
  final DownloadService downloadService;

  DownloadProvider(this.downloadService);

  final Map<String, DownloadProgress> _downloads = {};
  AppException? _lastError;

  Map<String, DownloadProgress> get downloads => _downloads;
  AppException? get lastError => _lastError;
  String? get errorMessage => _lastError != null ? ErrorMessages.getMessage(_lastError!) : null;
  String? get errorTitle => _lastError != null ? ErrorMessages.getTitle(_lastError!) : null;

  DownloadProgress? getDownloadProgress(String id) {
    return _downloads[id];
  }

  Future<void> downloadWallpaper({
    required String id,
    required String url,
    required String fileName,
    bool compress = true,
    int quality = 85,
  }) async {
    _lastError = null;
    _downloads[id] = DownloadProgress(
      id: id,
      progress: 0,
      total: 100,
      isDownloading: true,
      isComplete: false,
    );
    notifyListeners();

    try {
      final notificationId = id.hashCode.abs();

      await downloadService.showDownloadNotification(
        notificationId: notificationId,
        title: fileName,
        progress: 0,
        maxProgress: 100,
      );

      final filePath = await downloadService.downloadWallpaper(
        url,
        fileName,
        (received, total) {
          _downloads[id] = DownloadProgress(
            id: id,
            progress: received,
            total: total,
            isDownloading: true,
            isComplete: false,
          );
          notifyListeners();

          downloadService.showDownloadNotification(
            notificationId: notificationId,
            title: fileName,
            progress: received,
            maxProgress: total,
          );
        },
        compress: compress,
        quality: quality,
      );

      final finalTotal = _downloads[id]?.total ?? 100;
      
      _downloads[id] = DownloadProgress(
        id: id,
        progress: finalTotal,
        total: finalTotal,
        isDownloading: false,
        isComplete: true,
        filePath: filePath,
      );
      notifyListeners();

      await downloadService.showDownloadNotification(
        notificationId: notificationId,
        title: fileName,
        progress: finalTotal,
        maxProgress: finalTotal,
        isComplete: true,
        filePath: filePath,
      );
    } on AppException catch (e) {
      _lastError = e;
      _downloads[id] = DownloadProgress(
        id: id,
        progress: 0,
        total: 100,
        isDownloading: false,
        isComplete: false,
        hasError: true,
      );
      notifyListeners();
    } catch (e) {
      _lastError = ErrorMapper.mapGenericException(e);
      _downloads[id] = DownloadProgress(
        id: id,
        progress: 0,
        total: 100,
        isDownloading: false,
        isComplete: false,
        hasError: true,
      );
      notifyListeners();
    }
  }

  /// Clears the last error
  void clearError() {
    _lastError = null;
    notifyListeners();
  }
}

class DownloadProgress {
  final String id;
  final int progress;
  final int total;
  final bool isDownloading;
  final bool isComplete;
  final bool hasError;
  final String? filePath;

  DownloadProgress({
    required this.id,
    required this.progress,
    required this.total,
    required this.isDownloading,
    required this.isComplete,
    this.hasError = false,
    this.filePath,
  });

  double get percentage => total > 0 ? (progress / total) : 0.0;
}

