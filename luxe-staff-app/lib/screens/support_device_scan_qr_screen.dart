import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/p2p_service.dart';

class SupportDeviceScanQRScreen extends StatefulWidget {
  const SupportDeviceScanQRScreen({super.key});

  @override
  State<SupportDeviceScanQRScreen> createState() =>
      _SupportDeviceScanQRScreenState();
}

class _SupportDeviceScanQRScreenState extends State<SupportDeviceScanQRScreen> {
  late MobileScannerController _cameraController;
  bool _isSubmitting = false;
  String? _scannedQR;
  bool _torchEnabled = false;

  @override
  void initState() {
    super.initState();
    _cameraController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  Future<void> _submitQR(String qrToken) async {
    if (qrToken.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng quét hoặc nhập mã QR')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Gửi kết quả quét QR về máy chính
      await P2PService().sendMessage(
        P2PMessage(type: P2PMessageType.qrResponse, data: {'qrToken': qrToken}),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Đã gửi mã QR'),
            backgroundColor: Colors.green,
          ),
        );

        // Quay lại home sau 1 giây
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          Navigator.of(context).pop();
          // Gửi returnHome message
          P2PService().sendMessage(
            P2PMessage(type: P2PMessageType.returnHome, data: {}),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _rejectQR() async {
    // Gửi reject response về máy chính
    await P2PService().sendMessage(
      P2PMessage(
        type: P2PMessageType.qrResponse,
        data: {'qrToken': null, 'rejected': true},
      ),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✓ Đã từ chối'),
          backgroundColor: Colors.orange,
        ),
      );

      // Quay lại home
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        Navigator.of(context).pop();
        P2PService().sendMessage(
          P2PMessage(type: P2PMessageType.returnHome, data: {}),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quét mã QR'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _rejectQR,
        ),
        actions: [
          // Torch toggle button
          IconButton(
            icon: Icon(
              _torchEnabled ? Icons.flashlight_on : Icons.flashlight_off,
            ),
            onPressed: () {
              setState(() => _torchEnabled = !_torchEnabled);
              _cameraController.toggleTorch();
            },
          ),
        ],
      ),
      body: _scannedQR == null ? _buildCameraView() : _buildConfirmationView(),
    );
  }

  Widget _buildCameraView() {
    return Stack(
      children: [
        // Camera view
        MobileScanner(
          controller: _cameraController,
          onDetect: (capture) {
            final List<Barcode> barcodes = capture.barcodes;
            for (final barcode in barcodes) {
              if (barcode.rawValue != null) {
                print('DEBUG: QR code detected: ${barcode.rawValue}');
                setState(() {
                  _scannedQR = barcode.rawValue;
                });
                break;
              }
            }
          },
          onScannerStarted: (arguments) {
            print('DEBUG: Scanner started');
          },
        ),

        // Overlay
        Container(
          color: Colors.black.withOpacity(0.3),
          child: Center(
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.qr_code_scanner,
                    size: 60,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Đặt mã QR vào khung',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Info at bottom
        Positioned(
          bottom: 32,
          left: 0,
          right: 0,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Hãy giữ yên thiết bị và chờ quét tự động',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmationView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 32),

          // Success icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.green[100],
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_circle, size: 50, color: Colors.green[700]),
          ),

          const SizedBox(height: 24),

          // QR Token
          Center(
            child: Text(
              'Mã QR đã quét',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: SelectableText(
              _scannedQR!,
              style: const TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
                wordSpacing: 2,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 40),

          // Action buttons
          ElevatedButton.icon(
            onPressed: _isSubmitting ? null : () => _submitQR(_scannedQR!),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              disabledBackgroundColor: Colors.grey[300],
            ),
            icon: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.check_circle),
            label: Text(
              _isSubmitting ? 'Đang gửi...' : 'Xác nhận',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 12),

          // Scan again button
          OutlinedButton.icon(
            onPressed: _isSubmitting
                ? null
                : () {
                    setState(() => _scannedQR = null);
                  },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.blue,
              side: const BorderSide(color: Colors.blue),
              padding: const EdgeInsets.symmetric(vertical: 16),
              disabledForegroundColor: Colors.grey[400],
            ),
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text(
              'Quét lại',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 12),

          // Reject button
          OutlinedButton.icon(
            onPressed: _isSubmitting ? null : _rejectQR,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              padding: const EdgeInsets.symmetric(vertical: 16),
              disabledForegroundColor: Colors.grey[400],
            ),
            icon: const Icon(Icons.close),
            label: const Text(
              'Từ chối',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
