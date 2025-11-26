import 'package:flutter/material.dart';
import 'package:luxe_guest_app/config/app_config.dart';
import 'package:luxe_guest_app/services/storage_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';

/// Debug dialog widget for development mode
class DebugDialog extends StatefulWidget {
  final String currentUrl;
  final VoidCallback? onUrlChanged;

  const DebugDialog({super.key, required this.currentUrl, this.onUrlChanged});

  @override
  State<DebugDialog> createState() => _DebugDialogState();
}

class _DebugDialogState extends State<DebugDialog>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic> _storageData = {};
  PackageInfo? _packageInfo;
  String _deviceInfo = 'Loading...';
  late TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _urlController = TextEditingController(text: widget.currentUrl);
    _loadDebugData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _loadDebugData() async {
    // Load storage data
    final storage = StorageService();
    _storageData = storage.getAllData();

    // Load package info
    _packageInfo = await PackageInfo.fromPlatform();

    // Load device info
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      _deviceInfo =
          'Android ${androidInfo.version.release} (SDK ${androidInfo.version.sdkInt})';
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      _deviceInfo = 'iOS ${iosInfo.systemVersion}';
    } else {
      _deviceInfo = Platform.operatingSystem;
    }

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = AppConfig();

    return Dialog(
      backgroundColor: Colors.black87,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '🐛 Debug Info',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(color: Colors.white30),
            const SizedBox(height: 8),

            // Tabs
            TabBar(
              controller: _tabController,
              indicatorColor: Colors.blue,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              tabs: const [
                Tab(text: 'Config'),
                Tab(text: 'URL'),
                Tab(text: 'Storage'),
                Tab(text: 'Device'),
              ],
            ),
            const SizedBox(height: 16),

            // Tab views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildConfigTab(config),
                  _buildUrlTab(),
                  _buildStorageTab(),
                  _buildDeviceTab(),
                ],
              ),
            ),

            // Actions
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _loadDebugData,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _clearStorage,
                  icon: const Icon(Icons.delete_forever),
                  label: const Text('Clear Storage'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigTab(AppConfig config) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('App Name', config.appName),
          _buildInfoRow('App Version', config.appVersion),
          _buildInfoRow('Environment', config.environment),
          _buildInfoRow('Guest App URL', config.guestAppUrl),
          _buildInfoRow('Is Development', config.isDevelopment.toString()),
          if (_packageInfo != null) ...[
            const Divider(color: Colors.white30),
            _buildInfoRow('Package Name', _packageInfo!.packageName),
            _buildInfoRow('Build Number', _packageInfo!.buildNumber),
          ],
        ],
      ),
    );
  }

  Widget _buildUrlTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Current URL', widget.currentUrl),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              widget.currentUrl,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Change URL',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _urlController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Enter new URL',
              hintStyle: const TextStyle(color: Colors.white60),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.white30),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.white30),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.blue),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _changeUrl,
                  icon: const Icon(Icons.check),
                  label: const Text('Apply'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    _urlController.text = widget.currentUrl;
                  },
                  icon: const Icon(Icons.close),
                  label: const Text('Reset'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStorageTab() {
    if (_storageData.isEmpty) {
      return const Center(
        child: Text('No storage data', style: TextStyle(color: Colors.white60)),
      );
    }

    return ListView.builder(
      itemCount: _storageData.length,
      itemBuilder: (context, index) {
        final key = _storageData.keys.elementAt(index);
        final value = _storageData[key];
        return Card(
          color: Colors.white10,
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(
              key,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              value.toString(),
              style: const TextStyle(color: Colors.white70),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteStorageKey(key),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDeviceTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Platform', Platform.operatingSystem),
          _buildInfoRow('Device Info', _deviceInfo),
          _buildInfoRow('Locale', Platform.localeName),
          _buildInfoRow(
            'Number of Processors',
            Platform.numberOfProcessors.toString(),
          ),
          const Divider(color: Colors.white30),
          _buildInfoRow(
            'Screen Size',
            '${MediaQuery.of(context).size.width.toInt()} x ${MediaQuery.of(context).size.height.toInt()}',
          ),
          _buildInfoRow(
            'Pixel Ratio',
            MediaQuery.of(context).devicePixelRatio.toStringAsFixed(2),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Future<void> _clearStorage() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black87,
        title: const Text(
          'Clear Storage?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'This will delete all stored data. Are you sure?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await StorageService().clear();
      await _loadDebugData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Storage cleared'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _deleteStorageKey(String key) async {
    await StorageService().remove(key);
    await _loadDebugData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Deleted: $key'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Future<void> _changeUrl() async {
    final newUrl = _urlController.text.trim();

    if (newUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('URL cannot be empty'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!newUrl.startsWith('http://') && !newUrl.startsWith('https://')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('URL must start with http:// or https://'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Save to storage
    await StorageService().setString('custom_url', newUrl);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('URL saved! Reload the page to apply changes.'),
          backgroundColor: Colors.green,
        ),
      );

      // Call the callback to notify parent
      widget.onUrlChanged?.call();
    }
  }
}
