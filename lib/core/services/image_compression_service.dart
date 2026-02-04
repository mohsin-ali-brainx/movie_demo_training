import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Interface for image compression service to enable dependency injection and testing
abstract class ImageCompressionServiceInterface {
  Future<String?> compressImage({
    required String imagePath,
    required String outputPath,
    int quality = 85,
    int? maxWidth,
    int? maxHeight,
  });
  Future<Map<String, dynamic>> getImageInfo(String imagePath);
}

class ImageCompressionService implements ImageCompressionServiceInterface {
  @override
  Future<String?> compressImage({
    required String imagePath,
    required String outputPath,
    int quality = 85,
    int? maxWidth,
    int? maxHeight,
  }) async {
    try {
      final result = await compute(_compressImageInIsolate, {
        'inputPath': imagePath,
        'outputPath': outputPath,
        'quality': quality,
        'maxWidth': maxWidth,
        'maxHeight': maxHeight,
      });
      return result;
    } catch (e) {
      debugPrint('Compression error: $e');
      return null;
    }
  }

  static String? _compressImageInIsolate(Map<String, dynamic> params) {
    try {
      final inputFile = File(params['inputPath'] as String);
      if (!inputFile.existsSync()) {
        debugPrint('Input file does not exist: ${params['inputPath']}');
        return null;
      }

      final originalBytes = inputFile.readAsBytesSync();
      final originalSize = originalBytes.length;
      
      final image = img.decodeImage(originalBytes);
      if (image == null) {
        debugPrint('Failed to decode image');
        return null;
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
      
      final compressedSize = compressedBytes.length;
      final outputFile = File(params['outputPath'] as String);
      outputFile.writeAsBytesSync(compressedBytes);
      
      final compressionRatio = ((1 - compressedSize / originalSize) * 100).toStringAsFixed(1);
      final originalSizeKB = (originalSize / 1024).toStringAsFixed(1);
      final compressedSizeKB = (compressedSize / 1024).toStringAsFixed(1);
      
      debugPrint('✓ Compressed: ${originalSizeKB}KB -> ${compressedSizeKB}KB (${compressionRatio}% reduction)');
      
      return params['outputPath'] as String;
    } catch (e) {
      debugPrint('Isolate compression error: $e');
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>> getImageInfo(String imagePath) async {
    return await compute(_getImageInfoInIsolate, imagePath);
  }

  static Map<String, dynamic> _getImageInfoInIsolate(String imagePath) {
    try {
      final file = File(imagePath);
      if (!file.existsSync()) {
        return {'error': 'File not found'};
      }

      final bytes = file.readAsBytesSync();
      final image = img.decodeImage(bytes);
      
      if (image == null) {
        return {'error': 'Invalid image'};
      }

      return {
        'width': image.width,
        'height': image.height,
        'size': bytes.length,
        'format': image.format.toString(),
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }
}





