import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:luxe_guest_app/config/app_config.dart';
import 'package:luxe_guest_app/services/storage_service.dart';
import 'package:luxe_guest_app/widgets/debug_button.dart';
import 'package:luxe_guest_app/widgets/debug_dialog.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';

/// Main WebView screen for Luxe Guest App
class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String _currentUrl = '';
  bool _hasError = false;
  String _errorMessage = '';
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    _setupConnectivityListener();
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  void _initializeWebView() {
    final config = AppConfig();

    // Check if there's a custom URL saved in storage
    final customUrl = StorageService().getString('custom_url');
    _currentUrl = customUrl ?? config.guestAppUrl;

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (mounted) {
              setState(() {
                _isLoading = progress < 100;
              });
            }
          },
          onPageStarted: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = true;
                _hasError = false;
                _currentUrl = url;
              });
            }
          },
          onPageFinished: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = false;
                _currentUrl = url;
              });
            }
          },
          onWebResourceError: (WebResourceError error) {
            if (mounted) {
              setState(() {
                _isLoading = false;
                _hasError = true;
                _errorMessage = error.description;
              });
            }
          },
          onNavigationRequest: (NavigationRequest request) {
            // Allow all navigation
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(_currentUrl));
  }

  void _setupConnectivityListener() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      if (results.contains(ConnectivityResult.none)) {
        _showConnectivitySnackBar('No internet connection', Colors.red);
      } else {
        if (_hasError) {
          _reload();
          _showConnectivitySnackBar('Connection restored', Colors.green);
        }
      }
    });
  }

  void _showConnectivitySnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _reload() {
    setState(() {
      _hasError = false;
      _errorMessage = '';
    });
    _controller.reload();
  }

  // Reserved for future navigation features
  // ignore: unused_element
  void _goBack() async {
    if (await _controller.canGoBack()) {
      _controller.goBack();
    }
  }

  // Reserved for future navigation features
  // ignore: unused_element
  void _goForward() async {
    if (await _controller.canGoForward()) {
      _controller.goForward();
    }
  }

  void _showDebugDialog() {
    showDialog(
      context: context,
      builder: (context) =>
          DebugDialog(currentUrl: _currentUrl, onUrlChanged: _reloadWithNewUrl),
    );
  }

  Future<void> _reloadWithNewUrl() async {
    // Get the custom URL from storage
    final customUrl = StorageService().getString('custom_url');
    if (customUrl != null && customUrl.isNotEmpty) {
      _currentUrl = customUrl;
      await _controller.loadRequest(Uri.parse(customUrl));
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Loading new URL...'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // WebView
            if (!_hasError)
              WebViewWidget(controller: _controller)
            else
              _buildErrorScreen(),

            // Loading indicator
            if (_isLoading && !_hasError)
              const Center(child: CircularProgressIndicator()),

            // Debug button (only in development mode)
            DebugButton(onPressed: _showDebugDialog),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
            const SizedBox(height: 24),
            Text(
              'Unable to load page',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage.isNotEmpty
                  ? _errorMessage
                  : 'Please check your internet connection and try again.',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                if (AppConfig().isDevelopment)
                  OutlinedButton.icon(
                    onPressed: _showDebugDialog,
                    icon: const Icon(Icons.bug_report),
                    label: const Text('Debug'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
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
