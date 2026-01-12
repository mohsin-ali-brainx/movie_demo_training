import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class BatchImageProcessor {
  static Future<List<ImageProcessResult>> processBatch({
    required List<String> imagePaths,
    required String outputDirectory,
    int quality = 85,
    int? maxWidth,
    int? maxHeight,
    int maxConcurrent = 3,
  }) async {
    final results = <ImageProcessResult>[];
    final semaphore = Semaphore(maxConcurrent);
    
    final futures = imagePaths.map((imagePath) async {
      await semaphore.acquire();
      try {
        final result = await compute(_processImageInIsolate, {
          'inputPath': imagePath,
          'outputPath': '$outputDirectory/${_getFileName(imagePath)}',
          'quality': quality,
          'maxWidth': maxWidth,
          'maxHeight': maxHeight,
        });
        return result;
      } finally {
        semaphore.release();
      }
    });
    
    results.addAll(await Future.wait(futures));
    return results.where((r) => r.success).toList();
  }

  static ImageProcessResult _processImageInIsolate(Map<String, dynamic> params) {
    try {
      final inputFile = File(params['inputPath'] as String);
      if (!inputFile.existsSync()) {
        return ImageProcessResult(
          success: false, 
          error: 'File not found: ${params['inputPath']}',
        );
      }

      final originalBytes = inputFile.readAsBytesSync();
      final originalSize = originalBytes.length;
      
      final image = img.decodeImage(originalBytes);
      if (image == null) {
        return ImageProcessResult(
          success: false, 
          error: 'Failed to decode image',
        );
      }

      img.Image processedImage = image;
      
      if (params['maxWidth'] != null || params['maxHeight'] != null) {
        processedImage = img.copyResize(
          image,
          width: params['maxWidth'] as int?,
          height: params['maxHeight'] as int?,
          maintainAspect: true,
        );
      }

      final compressedBytes = img.encodeJpg(
        processedImage,
        quality: params['quality'] as int,
      );
      
      final outputFile = File(params['outputPath'] as String);
      final outputDir = outputFile.parent;
      if (!outputDir.existsSync()) {
        outputDir.createSync(recursive: true);
      }
      
      outputFile.writeAsBytesSync(compressedBytes);
      
      final compressionRatio = ((1 - compressedBytes.length / originalSize) * 100).toStringAsFixed(1);
      
      return ImageProcessResult(
        success: true,
        outputPath: params['outputPath'] as String,
        originalSize: originalSize,
        compressedSize: compressedBytes.length,
        compressionRatio: double.tryParse(compressionRatio),
      );
    } catch (e) {
      return ImageProcessResult(
        success: false, 
        error: e.toString(),
      );
    }
  }

  static String _getFileName(String path) {
    return path.split('/').last;
  }
}

class ImageProcessResult {
  final bool success;
  final String? outputPath;
  final int? originalSize;
  final int? compressedSize;
  final double? compressionRatio;
  final String? error;

  ImageProcessResult({
    required this.success,
    this.outputPath,
    this.originalSize,
    this.compressedSize,
    this.compressionRatio,
    this.error,
  });

  String get sizeReduction {
    if (originalSize == null || compressedSize == null) return 'N/A';
    final reduction = originalSize! - compressedSize!;
    final reductionKB = (reduction / 1024).toStringAsFixed(1);
    return '${reductionKB}KB saved';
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

