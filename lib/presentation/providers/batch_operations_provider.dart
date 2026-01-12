import 'package:flutter/foundation.dart';
import '../../core/services/batch_image_processor.dart';
import '../../core/services/thumbnail_generator_service.dart';

class BatchOperationsProvider with ChangeNotifier {
  bool _isProcessing = false;
  String? _error;
  int _totalItems = 0;
  int _processedItems = 0;
  String _currentOperation = '';
  List<String> _results = [];

  bool get isProcessing => _isProcessing;
  String? get error => _error;
  int get totalItems => _totalItems;
  int get processedItems => _processedItems;
  double get progress => _totalItems > 0 ? _processedItems / _totalItems : 0.0;
  String get currentOperation => _currentOperation;
  List<String> get results => _results;

  Future<List<ImageProcessResult>> processBatchImages({
    required List<String> imagePaths,
    required String outputDirectory,
    int quality = 85,
    int? maxWidth,
    int? maxHeight,
    int maxConcurrent = 3,
  }) async {
    _isProcessing = true;
    _error = null;
    _totalItems = imagePaths.length;
    _processedItems = 0;
    _currentOperation = 'Processing images...';
    _results = [];
    notifyListeners();

    try {
      final results = await BatchImageProcessor.processBatch(
        imagePaths: imagePaths,
        outputDirectory: outputDirectory,
        quality: quality,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        maxConcurrent: maxConcurrent,
      );

      _processedItems = _totalItems;
      _currentOperation = 'Completed';
      _results = results.map((r) => 
        r.success 
          ? '✓ ${_getFileName(r.outputPath!)} - ${r.sizeReduction}'
          : '✗ ${r.error}'
      ).toList();
      
      notifyListeners();
      return results;
    } catch (e) {
      _error = e.toString();
      _currentOperation = 'Error';
      notifyListeners();
      return [];
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<List<ThumbnailResult>> generateThumbnails({
    required List<String> imagePaths,
    required String outputDirectory,
    int thumbnailWidth = 300,
    int thumbnailHeight = 400,
    int quality = 85,
    int maxConcurrent = 4,
  }) async {
    _isProcessing = true;
    _error = null;
    _totalItems = imagePaths.length;
    _processedItems = 0;
    _currentOperation = 'Generating thumbnails...';
    _results = [];
    notifyListeners();

    try {
      final results = await ThumbnailGeneratorService.generateThumbnails(
        imagePaths: imagePaths,
        outputDirectory: outputDirectory,
        thumbnailWidth: thumbnailWidth,
        thumbnailHeight: thumbnailHeight,
        quality: quality,
        maxConcurrent: maxConcurrent,
      );

      _processedItems = _totalItems;
      _currentOperation = 'Completed';
      _results = results.map((r) => 
        r.success 
          ? '✓ ${_getFileName(r.outputPath!)} - ${r.dimensionInfo}'
          : '✗ ${r.error}'
      ).toList();
      
      notifyListeners();
      return results;
    } catch (e) {
      _error = e.toString();
      _currentOperation = 'Error';
      notifyListeners();
      return [];
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  void reset() {
    _isProcessing = false;
    _error = null;
    _totalItems = 0;
    _processedItems = 0;
    _currentOperation = '';
    _results = [];
    notifyListeners();
  }

  String _getFileName(String path) {
    return path.split('/').last;
  }
}

