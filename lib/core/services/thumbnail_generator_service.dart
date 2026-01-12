import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class ThumbnailGeneratorService {
  static Future<List<ThumbnailResult>> generateThumbnails({
    required List<String> imagePaths,
    required String outputDirectory,
    int thumbnailWidth = 300,
    int thumbnailHeight = 400,
    int quality = 85,
    int maxConcurrent = 4,
  }) async {
    final results = <ThumbnailResult>[];
    final semaphore = Semaphore(maxConcurrent);
    
    final futures = imagePaths.asMap().entries.map((entry) async {
      final index = entry.key;
      final imagePath = entry.value;
      
      await semaphore.acquire();
      try {
        final result = await compute(_generateThumbnailInIsolate, {
          'inputPath': imagePath,
          'outputPath': '$outputDirectory/thumb_${_getFileName(imagePath)}',
          'width': thumbnailWidth,
          'height': thumbnailHeight,
          'quality': quality,
          'index': index,
        });
        return result;
      } finally {
        semaphore.release();
      }
    });
    
    results.addAll(await Future.wait(futures));
    return results;
  }

  static ThumbnailResult _generateThumbnailInIsolate(Map<String, dynamic> params) {
    try {
      final inputFile = File(params['inputPath'] as String);
      if (!inputFile.existsSync()) {
        return ThumbnailResult(
          success: false,
          index: params['index'] as int,
          error: 'File not found: ${params['inputPath']}',
        );
      }

      final originalBytes = inputFile.readAsBytesSync();
      final originalSize = originalBytes.length;
      
      final image = img.decodeImage(originalBytes);
      if (image == null) {
        return ThumbnailResult(
          success: false,
          index: params['index'] as int,
          error: 'Failed to decode image',
        );
      }

      final thumbnail = img.copyResize(
        image,
        width: params['width'] as int,
        height: params['height'] as int,
        maintainAspect: true,
        interpolation: img.Interpolation.linear,
      );

      final thumbnailBytes = img.encodeJpg(
        thumbnail,
        quality: params['quality'] as int,
      );
      
      final outputFile = File(params['outputPath'] as String);
      final outputDir = outputFile.parent;
      if (!outputDir.existsSync()) {
        outputDir.createSync(recursive: true);
      }
      
      outputFile.writeAsBytesSync(thumbnailBytes);
      
      final sizeReduction = ((1 - thumbnailBytes.length / originalSize) * 100).toStringAsFixed(1);
      
      return ThumbnailResult(
        success: true,
        index: params['index'] as int,
        outputPath: params['outputPath'] as String,
        originalWidth: image.width,
        originalHeight: image.height,
        thumbnailWidth: thumbnail.width,
        thumbnailHeight: thumbnail.height,
        originalSize: originalSize,
        thumbnailSize: thumbnailBytes.length,
        sizeReduction: double.tryParse(sizeReduction),
      );
    } catch (e) {
      return ThumbnailResult(
        success: false,
        index: params['index'] as int,
        error: e.toString(),
      );
    }
  }

  static String _getFileName(String path) {
    return path.split('/').last;
  }

  static Future<ThumbnailResult> generateSingleThumbnail({
    required String imagePath,
    required String outputPath,
    int thumbnailWidth = 300,
    int thumbnailHeight = 400,
    int quality = 85,
  }) async {
    final result = await compute(_generateThumbnailInIsolate, {
      'inputPath': imagePath,
      'outputPath': outputPath,
      'width': thumbnailWidth,
      'height': thumbnailHeight,
      'quality': quality,
      'index': 0,
    });
    return result;
  }
}

class ThumbnailResult {
  final bool success;
  final int index;
  final String? outputPath;
  final int? originalWidth;
  final int? originalHeight;
  final int? thumbnailWidth;
  final int? thumbnailHeight;
  final int? originalSize;
  final int? thumbnailSize;
  final double? sizeReduction;
  final String? error;

  ThumbnailResult({
    required this.success,
    required this.index,
    this.outputPath,
    this.originalWidth,
    this.originalHeight,
    this.thumbnailWidth,
    this.thumbnailHeight,
    this.originalSize,
    this.thumbnailSize,
    this.sizeReduction,
    this.error,
  });

  String get sizeInfo {
    if (originalSize == null || thumbnailSize == null) return 'N/A';
    final originalKB = (originalSize! / 1024).toStringAsFixed(1);
    final thumbnailKB = (thumbnailSize! / 1024).toStringAsFixed(1);
    return '${originalKB}KB → ${thumbnailKB}KB';
  }

  String get dimensionInfo {
    if (originalWidth == null || originalHeight == null || 
        thumbnailWidth == null || thumbnailHeight == null) {
      return 'N/A';
    }
    return '${originalWidth}x${originalHeight} → ${thumbnailWidth}x${thumbnailHeight}';
  }
}

class Semaphore {
  final int maxCount;
  int _currentCount;
  final List<Completer<void>> _waitQueue = [];

  Semaphore(this.maxCount) : _currentCount = maxCount;

  Future<void> acquire() async {
    if (_currentCount > 0) {
      _currentCount--;
      return;
    }
    
    final completer = Completer<void>();
    _waitQueue.add(completer);
    return completer.future;
  }

  void release() {
    if (_waitQueue.isNotEmpty) {
      final completer = _waitQueue.removeAt(0);
      completer.complete();
    } else {
      _currentCount++;
    }
  }
}

