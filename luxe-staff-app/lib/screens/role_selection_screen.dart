import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/role.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/secure_storage_service.dart';
import '../services/p2p_service.dart';
import 'admin/admin_layout.dart';
import 'front_desk/front_desk_layout.dart';
import 'service_desk/service_desk_layout.dart';
import 'housekeeping/housekeeping_layout.dart';
import 'outlet/outlet_layout.dart';
import 'support_device_screen.dart';

class RoleSelectionScreen extends StatefulWidget {
  final User? currentUser;
  final bool fromAutoLogin;

  const RoleSelectionScreen({
    super.key,
    this.currentUser,
    this.fromAutoLogin = false,
  });

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  late TextEditingController _emailCtl;
  late TextEditingController _passwordCtl;
  bool _rememberMe = false;
  bool _isSupportDevice = false;
  String? _selectedRoleCode;
  bool _obscurePassword = true;
  bool _isLoading = false;

  final AuthService _authService = AuthService();
  final SecureStorageService _storage = SecureStorageService();
  User? _loggedInUser;

  // For endpoint debug
  late TextEditingController _endpointCtl;
  String? _currentEndpoint;

  @override
  void initState() {
    super.initState();
    _emailCtl = TextEditingController();
    _passwordCtl = TextEditingController();
    _endpointCtl = TextEditingController();
    _loggedInUser = widget.currentUser;

    // Load saved credentials
    _loadSavedCredentials();

    // Load endpoint override
    _loadEndpointOverride();

    // If coming from auto-login, navigate immediately
    if (widget.fromAutoLogin && _loggedInUser != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateBasedOnRole(_loggedInUser!);
      });
    }
  }

  Future<void> _loadEndpointOverride() async {
    final endpoint = await _storage.getEndpointOverride();
    setState(() {
      _currentEndpoint = endpoint;
      _endpointCtl.text = endpoint ?? '';
    });
  }

  Future<void> _loadSavedCredentials() async {
    final credentials = await _storage.getCredentials();
    if (credentials['email'] != null) {
      setState(() {
        _emailCtl.text = credentials['email']!;
        _rememberMe = credentials['rememberMe'] == 'true';
        _isSupportDevice = credentials['isSupportDevice'] == 'true';
        _selectedRoleCode = credentials['role'];

        if (_isSupportDevice && credentials['password'] != null) {
          _passwordCtl.text = credentials['password']!;
        }
      });
    }

    // Update available roles if user is already logged in
    if (_loggedInUser != null) {
      final roles = _getAvailableRoles();
      if (roles.isNotEmpty && _selectedRoleCode == null) {
        setState(() {
          _selectedRoleCode = roles.first['code'] as String;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailCtl.dispose();
    _passwordCtl.dispose();
    _endpointCtl.dispose();
    super.dispose();
  }

  void _setRemember(bool v) {
    setState(() => _rememberMe = v);
  }

  Future<void> _showEndpointDebugDialog() async {
    // Load current endpoint
    await _loadEndpointOverride();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Row(
          children: [
            Icon(Icons.bug_report, color: Colors.orange),
            SizedBox(width: 12),
            Text('Debug - API Endpoint'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tùy chỉnh API Endpoint (chỉ dành cho developer)',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _endpointCtl,
                decoration: InputDecoration(
                  labelText: 'Endpoint URL',
                  hintText: 'http://localhost:8088',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                minLines: 1,
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              if (_currentEndpoint != null && _currentEndpoint!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Endpoint hiện tại:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _currentEndpoint!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue[700],
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Endpoint mặc định (từ env):',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'localhost:8088',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          if (_currentEndpoint != null && _currentEndpoint!.isNotEmpty)
            TextButton(
              onPressed: () async {
                await _storage.clearEndpointOverride();
                setState(() {
                  _currentEndpoint = null;
                  _endpointCtl.clear();
                });
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Đã xóa endpoint override, quay về mặc định',
                      ),
                    ),
                  );
                }
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Xóa Override'),
            ),
          FilledButton(
            onPressed: () async {
              final newEndpoint = _endpointCtl.text.trim();
              if (newEndpoint.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Endpoint không được để trống')),
                );
                return;
              }

              await _storage.saveEndpointOverride(newEndpoint);
              setState(() => _currentEndpoint = newEndpoint);

              if (mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã lưu endpoint override')),
                );
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getAvailableRoles() {
    if (_loggedInUser == null) return [];

    final roles = <Map<String, dynamic>>[];

    // IT có thể truy cập tất cả roles
    if (_loggedInUser!.isIT) {
      roles.addAll([
        {'code': Role.it, 'info': Role.roleInfo[Role.it]!},
        {'code': Role.manager, 'info': Role.roleInfo[Role.manager]!},
        {'code': Role.frontDesk, 'info': Role.roleInfo[Role.frontDesk]!},
        {'code': Role.serviceDesk, 'info': Role.roleInfo[Role.serviceDesk]!},
        {'code': Role.outlet, 'info': Role.roleInfo[Role.outlet]!},
        {'code': Role.housekeeping, 'info': Role.roleInfo[Role.housekeeping]!},
      ]);
    } else if (_loggedInUser!.isManager) {
      // Manager có thể truy cập Manager và các role staff
      roles.addAll([
        {'code': Role.manager, 'info': Role.roleInfo[Role.manager]!},
        {'code': Role.frontDesk, 'info': Role.roleInfo[Role.frontDesk]!},
        {'code': Role.serviceDesk, 'info': Role.roleInfo[Role.serviceDesk]!},
        {'code': Role.outlet, 'info': Role.roleInfo[Role.outlet]!},
        {'code': Role.housekeeping, 'info': Role.roleInfo[Role.housekeeping]!},
      ]);
    } else {
      // Staff chỉ truy cập role của mình
      final roleInfo = Role.roleInfo[_loggedInUser!.roleCode];
      if (roleInfo != null) {
        roles.add({'code': _loggedInUser!.roleCode, 'info': roleInfo});
      }
    }

    return roles;
  }

  Future<void> _navigateBasedOnRole(User user) async {
    // Check from storage if this is a support device
    final credentials = await _storage.getCredentials();
    final isSupportDevice = credentials['isSupportDevice'] == 'true';

    // If support device, go to support device screen
    if (isSupportDevice) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) =>
                SupportDeviceScreen(user: user, port: user.port ?? 10001),
          ),
        );
      }
      return;
    }

    // Otherwise, navigate based on role
    final roleCode = _selectedRoleCode ?? user.roleCode;
    Widget targetScreen;
    bool needsAutoScan = false;

    switch (roleCode) {
      case Role.itRoleCode:
      case Role.managerRoleCode:
        targetScreen = AdminLayout(currentUser: user, selectedRole: roleCode);
        break;
      case Role.frontDeskRoleCode:
        targetScreen = FrontDeskLayout(currentUser: user);
        needsAutoScan = true;
        break;
      case Role.serviceDeskRoleCode:
        targetScreen = ServiceDeskLayout(currentUser: user);
        break;
      case Role.housekeepingRoleCode:
        targetScreen = HousekeepingLayout(currentUser: user);
        break;
      case Role.outletRoleCode:
        targetScreen = OutletLayout(currentUser: user);
        needsAutoScan = true;
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Role này chưa được triển khai'),
            duration: Duration(seconds: 2),
          ),
        );
        return;
    }

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (context) => targetScreen));

    // Auto-scan for support device if role is FrontDesk or Outlet
    if (needsAutoScan) {
      _startAutoScanAfterLogin();
    }
  }

  void _startAutoScanAfterLogin() {
    // Show snackbar notification
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đang tự động quét thiết bị hỗ trợ...'),
            duration: Duration(seconds: 3),
            backgroundColor: Colors.blue,
          ),
        );

        // Thực hiện auto-scan thật sự
        _performAutoScan();
      }
    });
  }

  Future<void> _performAutoScan() async {
    if (_loggedInUser == null) return;

    try {
      // Get local IP để xác định subnet
      String? localIP = await _getLocalIP();
      if (localIP == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Không tìm thấy mạng WiFi cục bộ'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      // Lấy subnet (192.168.1)
      final subnet = localIP.substring(0, localIP.lastIndexOf('.'));

      // Lấy port từ user, mặc định là 10001 nếu không có
      final port = _loggedInUser!.port ?? 10001;

      // Quét song song tất cả IP với timeout 60 giây
      await _performNetworkScan(subnet, localIP, port);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi quét mạng: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<String?> _getLocalIP() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          // Tìm IP trong dải 192.168.x.x (local network)
          if (addr.address.startsWith('192.168.')) {
            return addr.address;
          }
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> _performNetworkScan(
    String subnet,
    String localIP,
    int port,
  ) async {
    // Quét song song tất cả IP với timeout
    final List<Future<bool>> scanTasks = [];
    for (int i = 1; i <= 254; i++) {
      final ip = '$subnet.$i';
      if (ip != localIP) {
        scanTasks.add(_checkAndConnectToDevice(ip, port));
      }
    }

    // Scan với timeout 60 giây
    bool deviceFound = false;
    try {
      await Future.any([
        Future(() async {
          await for (final result in Stream.fromFutures(scanTasks)) {
            if (result && !deviceFound) {
              deviceFound = true;
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✓ Đã kết nối thiết bị hỗ trợ!'),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
              break; // Tìm thấy rồi thì dừng
            }
          }
        }),
        Future.delayed(const Duration(seconds: 60)), // Timeout 60 giây
      ]);

      if (!deviceFound && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không tìm thấy thiết bị hỗ trợ'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      // Timeout hoặc lỗi khác
    }
  }

  Future<bool> _checkAndConnectToDevice(String ip, int port) async {
    try {
      // Thử kết nối với timeout ngắn
      final socket = await Socket.connect(
        ip,
        port,
        timeout: const Duration(milliseconds: 500),
      );

      // Tìm thấy thiết bị, đóng socket test và kết nối chính thức
      await socket.close();

      // Kết nối chính thức qua P2PService
      await P2PService().connectToSupportDevice(ip, port);

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> _handleLogin() async {
    final email = _emailCtl.text.trim();
    final password = _passwordCtl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập email và mật khẩu')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Call login API
      final authResponse = await _authService.staffLogin(
        email: email,
        password: password,
      );

      // Save credentials
      await _storage.saveCredentials(
        email: email,
        role: authResponse.user.roleCode,
        password: _isSupportDevice ? password : null,
        isSupportDevice: _isSupportDevice,
        rememberMe: _rememberMe,
      );

      // Save token and port
      await _storage.saveToken(authResponse.token);
      if (authResponse.port != null) {
        await _storage.savePort(authResponse.port!);
      }

      // Update logged in user
      setState(() {
        _loggedInUser = authResponse.user;
        _isLoading = false;
      });

      if (!mounted) return;

      // Navigate based on role
      _navigateBasedOnRole(authResponse.user);
    } catch (e) {
      setState(() => _isLoading = false);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đăng nhập thất bại: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lấy danh sách roles mà user có quyền truy cập
    final availableRoles = _getAvailableRoles();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero banner
            GestureDetector(
              onLongPress: _showEndpointDebugDialog,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 18,
                  horizontal: 16,
                ),
                margin: const EdgeInsets.only(
                  top: 32,
                  left: 32,
                  right: 32,
                  bottom: 16,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'LUXE HOTEL insider',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Vui lòng đăng nhập với vai trò tương ứng',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: _buildLoginPanel(
                    showRoleDropdown: true,
                    availableRoles: availableRoles,
                    selectedRole: _selectedRoleCode,
                    onRoleChanged: (v) => setState(() => _selectedRoleCode = v),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginPanel({
    bool showRoleDropdown = false,
    List<Map<String, dynamic>>? availableRoles,
    String? selectedRole,
    ValueChanged<String?>? onRoleChanged,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Đăng nhập',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emailCtl,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordCtl,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Mật khẩu',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    tooltip: _obscurePassword ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                  ),
                ),
              ),

              const SizedBox(height: 16),
              // Checkbox cho Đăng nhập dưới vai trò thiết bị hỗ trợ
              GestureDetector(
                onTap: () {
                  setState(() => _isSupportDevice = !_isSupportDevice);
                },
                child: Row(
                  children: [
                    Checkbox(
                      value: _isSupportDevice,
                      onChanged: (v) {
                        setState(() => _isSupportDevice = v ?? false);
                      },
                    ),
                    const Expanded(
                      child: Text(
                        'Đăng nhập dưới vai trò thiết bị hỗ trợ',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    onChanged: (v) => _setRemember(v ?? true),
                  ),
                  const Text('Ghi nhớ tôi'),
                  const Spacer(),
                  FilledButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Đăng nhập'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Nút Quên mật khẩu
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        title: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.orange[600]),
                            const SizedBox(width: 12),
                            const Text('Quên mật khẩu'),
                          ],
                        ),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Vui lòng liên hệ với bộ phận IT để khôi phục mật khẩu.\nKhuyến nghị gặp trực tiếp để xác minh danh tính.',
                              style: TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue[200]!),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Thông tin liên hệ IT:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.email,
                                        size: 18,
                                        color: Colors.blue[600],
                                      ),
                                      const SizedBox(width: 8),
                                      const Text('admin@luxe.com'),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.phone,
                                        size: 18,
                                        color: Colors.blue[600],
                                      ),
                                      const SizedBox(width: 8),
                                      const Text('0123 456 789'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text('Đóng'),
                          ),
                        ],
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text(
                    'Quên mật khẩu?',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatefulWidget {
  final String roleCode;
  final RoleInfo roleInfo;
  final VoidCallback onTap;

  const _RoleCard({
    Key? key,
    required this.roleCode,
    required this.roleInfo,
    required this.onTap,
  }) : super(key: key);

  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final baseColor = Color(widget.roleInfo.color);
    final bgColor = baseColor.withValues(alpha: _isHovering ? 0.12 : 0.06);
    final borderColor = baseColor.withValues(alpha: _isHovering ? 0.6 : 0.25);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: _isHovering
              ? [
                  BoxShadow(
                    color: baseColor.withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            splashColor: baseColor.withValues(alpha: 0.2),
            highlightColor: baseColor.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    _iconForRole(widget.roleCode),
                    size: 56,
                    color: baseColor,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    widget.roleInfo.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: baseColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.roleInfo.description,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconForRole(String code) {
    switch (code) {
      case Role.it:
        return Icons.computer;
      case Role.manager:
        return Icons.bar_chart;
      case Role.frontDesk:
        return Icons.apartment;
      case Role.serviceDesk:
        return Icons.support_agent;
      case Role.outlet:
        return Icons.restaurant;
      case Role.housekeeping:
        return Icons.cleaning_services;
      default:
        return Icons.badge_outlined;
    }
  }
}
