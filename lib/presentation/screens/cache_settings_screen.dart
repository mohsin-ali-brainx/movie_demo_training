import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cache_provider.dart';

class CacheSettingsScreen extends StatefulWidget {
  const CacheSettingsScreen({super.key});

  @override
  State<CacheSettingsScreen> createState() => _CacheSettingsScreenState();
}

class _CacheSettingsScreenState extends State<CacheSettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<CacheProvider>(context, listen: false);
      provider.refreshCacheStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cache Settings'),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.black,
      body: Consumer<CacheProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.cacheStats['fileCount'] == 0) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildCacheInfoCard(provider),
              const SizedBox(height: 16),
              _buildCacheActionsCard(provider),
              const SizedBox(height: 16),
              _buildCacheInfoSection(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCacheInfoCard(CacheProvider provider) {
    final stats = provider.cacheStats;
    final sizeMB = stats['totalSizeMB'] as String;
    final fileCount = stats['fileCount'] as int;

    return Card(
      color: Colors.grey[900],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cache Information',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Size:',
                  style: TextStyle(color: Colors.grey),
                ),
                Text(
                  '$sizeMB MB',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Cached Images:',
                  style: TextStyle(color: Colors.grey),
                ),
                Text(
                  '$fileCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCacheActionsCard(CacheProvider provider) {
    return Card(
      color: Colors.grey[900],
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.refresh, color: Colors.blue),
            title: const Text(
              'Refresh Cache Stats',
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              provider.refreshCacheStats();
            },
          ),
          const Divider(color: Colors.grey),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.orange),
            title: const Text(
              'Clear Old Cache (7+ days)',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Remove images cached for more than 7 days',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            onTap: () {
              _showClearOldCacheDialog(provider);
            },
          ),
          const Divider(color: Colors.grey),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text(
              'Clear All Cache',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Remove all cached images',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            onTap: () {
              _showClearAllCacheDialog(provider);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCacheInfoSection() {
    return Card(
      color: Colors.grey[900],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'About Image Cache',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '• Images are cached to improve loading speed',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Cache size limit: 200 MB',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Maximum cached items: 200',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Cache duration: 30 days',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _showClearOldCacheDialog(CacheProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Clear Old Cache?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'This will remove images cached for more than 7 days. Continue?',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.clearOldCache();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Old cache cleared successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showClearAllCacheDialog(CacheProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Clear All Cache?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'This will remove all cached images. You will need to reload images when viewing them again. Continue?',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.clearCache();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cache cleared successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}





