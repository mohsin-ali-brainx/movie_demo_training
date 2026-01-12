import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../providers/batch_operations_provider.dart';

class BatchOperationsScreen extends StatefulWidget {
  const BatchOperationsScreen({super.key});

  @override
  State<BatchOperationsScreen> createState() => _BatchOperationsScreenState();
}

class _BatchOperationsScreenState extends State<BatchOperationsScreen> {
  final List<String> _selectedImages = [];
  String _outputDirectory = '';
  int _quality = 85;
  int _maxWidth = 1920;
  int _maxHeight = 2560;
  int _thumbnailWidth = 300;
  int _thumbnailHeight = 400;
  int _maxConcurrent = 3;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeOutputDirectory();
  }

  Future<void> _initializeOutputDirectory() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      setState(() {
        _outputDirectory = '${directory.path}/batch_processed';
        _isInitialized = true;
      });
    } catch (e) {
      debugPrint('Error initializing directory: $e');
    }
  }

  Future<void> _selectImages() async {
    final downloadDir = Directory('/storage/emulated/0/Download');
    
    if (!await downloadDir.exists()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Download directory not found')),
      );
      return;
    }

    final files = downloadDir.listSync()
        .whereType<File>()
        .where((file) {
          final ext = file.path.toLowerCase();
          return ext.endsWith('.jpg') || 
                 ext.endsWith('.jpeg') || 
                 ext.endsWith('.png');
        })
        .map((file) => file.path)
        .toList();

    if (files.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No images found in Download folder')),
      );
      return;
    }

    if (!mounted) return;

    final selected = await showDialog<List<String>>(
      context: context,
      builder: (context) => _ImageSelectionDialog(files: files),
    );

    if (selected != null) {
      setState(() {
        _selectedImages.clear();
        _selectedImages.addAll(selected);
      });
    }
  }

  Future<void> _processBatchImages() async {
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select images first')),
      );
      return;
    }

    final provider = Provider.of<BatchOperationsProvider>(context, listen: false);
    
    final results = await provider.processBatchImages(
      imagePaths: _selectedImages,
      outputDirectory: _outputDirectory,
      quality: _quality,
      maxWidth: _maxWidth,
      maxHeight: _maxHeight,
      maxConcurrent: _maxConcurrent,
    );

    if (mounted) {
      final successCount = results.where((r) => r.success).length;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Processed $successCount/${_selectedImages.length} images'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _generateThumbnails() async {
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select images first')),
      );
      return;
    }

    final provider = Provider.of<BatchOperationsProvider>(context, listen: false);
    
    final results = await provider.generateThumbnails(
      imagePaths: _selectedImages,
      outputDirectory: _outputDirectory,
      thumbnailWidth: _thumbnailWidth,
      thumbnailHeight: _thumbnailHeight,
      quality: _quality,
      maxConcurrent: _maxConcurrent,
    );

    if (mounted) {
      final successCount = results.where((r) => r.success).length;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Generated $successCount/${_selectedImages.length} thumbnails'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Batch Operations'),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.black,
      body: Consumer<BatchOperationsProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSection(
                  title: 'Selected Images',
                  child: Column(
                    children: [
                      ElevatedButton.icon(
                        onPressed: provider.isProcessing ? null : _selectImages,
                        icon: const Icon(Icons.folder_open),
                        label: Text(
                          _selectedImages.isEmpty 
                            ? 'Select Images' 
                            : '${_selectedImages.length} images selected',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                      if (_selectedImages.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Images from Download folder',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildSection(
                  title: 'Compression Settings',
                  child: Column(
                    children: [
                      _buildSlider(
                        label: 'Quality: $_quality%',
                        value: _quality.toDouble(),
                        min: 50,
                        max: 100,
                        onChanged: provider.isProcessing 
                          ? null 
                          : (value) => setState(() => _quality = value.toInt()),
                      ),
                      _buildSlider(
                        label: 'Max Width: $_maxWidth',
                        value: _maxWidth.toDouble(),
                        min: 800,
                        max: 3840,
                        divisions: 10,
                        onChanged: provider.isProcessing 
                          ? null 
                          : (value) => setState(() => _maxWidth = value.toInt()),
                      ),
                      _buildSlider(
                        label: 'Max Height: $_maxHeight',
                        value: _maxHeight.toDouble(),
                        min: 1200,
                        max: 5120,
                        divisions: 10,
                        onChanged: provider.isProcessing 
                          ? null 
                          : (value) => setState(() => _maxHeight = value.toInt()),
                      ),
                      _buildSlider(
                        label: 'Max Concurrent: $_maxConcurrent',
                        value: _maxConcurrent.toDouble(),
                        min: 1,
                        max: 5,
                        divisions: 4,
                        onChanged: provider.isProcessing 
                          ? null 
                          : (value) => setState(() => _maxConcurrent = value.toInt()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildSection(
                  title: 'Thumbnail Settings',
                  child: Column(
                    children: [
                      _buildSlider(
                        label: 'Thumbnail Width: $_thumbnailWidth',
                        value: _thumbnailWidth.toDouble(),
                        min: 150,
                        max: 600,
                        divisions: 9,
                        onChanged: provider.isProcessing 
                          ? null 
                          : (value) => setState(() => _thumbnailWidth = value.toInt()),
                      ),
                      _buildSlider(
                        label: 'Thumbnail Height: $_thumbnailHeight',
                        value: _thumbnailHeight.toDouble(),
                        min: 200,
                        max: 800,
                        divisions: 12,
                        onChanged: provider.isProcessing 
                          ? null 
                          : (value) => setState(() => _thumbnailHeight = value.toInt()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (provider.isProcessing) ...[
                  _buildProgressSection(provider),
                  const SizedBox(height: 16),
                ],
                ElevatedButton.icon(
                  onPressed: provider.isProcessing || _selectedImages.isEmpty
                    ? null
                    : _processBatchImages,
                  icon: const Icon(Icons.compress),
                  label: const Text('Process Batch Images'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: provider.isProcessing || _selectedImages.isEmpty
                    ? null
                    : _generateThumbnails,
                  icon: const Icon(Icons.image),
                  label: const Text('Generate Thumbnails'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
                if (provider.results.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _buildSection(
                    title: 'Results',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: provider.results.take(10).map((result) => 
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            result,
                            style: TextStyle(
                              color: result.startsWith('✓') 
                                ? Colors.green 
                                : Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ).toList(),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    int? divisions,
    required ValueChanged<double>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
          activeColor: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildProgressSection(BatchOperationsProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            provider.currentOperation,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: provider.progress,
            backgroundColor: Colors.grey[700],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            '${provider.processedItems} / ${provider.totalItems}',
            style: const TextStyle(color: Colors.white70),
          ),
          if (provider.error != null) ...[
            const SizedBox(height: 8),
            Text(
              'Error: ${provider.error}',
              style: const TextStyle(color: Colors.red),
            ),
          ],
        ],
      ),
    );
  }
}

class _ImageSelectionDialog extends StatefulWidget {
  final List<String> files;

  const _ImageSelectionDialog({required this.files});

  @override
  State<_ImageSelectionDialog> createState() => _ImageSelectionDialogState();
}

class _ImageSelectionDialogState extends State<_ImageSelectionDialog> {
  final Set<String> _selectedFiles = {};

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Images'),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: ListView.builder(
          itemCount: widget.files.length,
          itemBuilder: (context, index) {
            final file = widget.files[index];
            final isSelected = _selectedFiles.contains(file);
            
            return CheckboxListTile(
              title: Text(
                file.split('/').last,
                style: const TextStyle(fontSize: 12),
              ),
              value: isSelected,
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _selectedFiles.add(file);
                  } else {
                    _selectedFiles.remove(file);
                  }
                });
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context, _selectedFiles.toList());
          },
          child: Text('Select (${_selectedFiles.length})'),
        ),
      ],
    );
  }
}

