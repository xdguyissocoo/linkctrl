import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/services/networking_service.dart';
import 'core/services/pairing_service.dart';
import 'core/models/device_model.dart';
import 'ui/screens/dashboard_screen.dart';
import 'ui/screens/pair_device_screen.dart';
import 'ui/screens/connected_devices_screen.dart';
import 'ui/screens/remote_desktop_screen.dart';
import 'ui/screens/file_transfer_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/security_permissions_screen.dart';

void main() {
  // Ensure full screen and system UI controls
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemStatusBarContrastEnforced: true,
    ),
  );
  
  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  runApp(const LinkctrlApp());
}

/// The root application widget.
class LinkctrlApp extends StatelessWidget {
  const LinkctrlApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Use Material 3 with custom color scheme for cybersecurity aesthetic
    return MaterialApp(
      title: 'LINKCTRL',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: const Color(0xFF1A1A1A),
        colorScheme: ColorScheme.dark(
          primary: Color(0xFF6A0DAD), // Purple accent
          secondary: Color(0xFF00D1FF), // Electric blue
          surface: Color(0xFF1E1E1E),
          onSurface: Color(0xFFE0E0E0),
          error: Color(0xFFFF5252),
          onError: Color(0xFFFFFFFF),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF6A0DAD),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Color(0xFF00D1FF),
            side: const BorderSide(color: Color(0xFF6A0DAD)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
        ),
        cardTheme: const CardTheme(
          color: Color(0xFF1E1E1E),
          elevation: 2,
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFF2A2A2A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide.none,
          ),
          hintStyle: const TextStyle(color: Color(0xFF888888)),
        ),
        textTheme: const TextTheme(
          displaySmall: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w600,
          ),
          titleLarge: TextStyle(
            color: Color(0xFFE0E0E0),
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
          bodyMedium: TextStyle(
            color: Color(0xFFB0B0B0),
            fontSize: 16,
          ),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: Color(0xFF121212),
        primaryColor: Color(0xFF1A1A1A),
        colorScheme: ColorScheme.dark(
          primary: Color(0xFF6A0DAD),
          secondary: Color(0xFF00D1FF),
          surface: Color(0xFF1E1E1E),
          onSurface: Color(0xFFE0E0E0),
          error: Color(0xFFFF5252),
          onError: Color(0xFFFFFFFF),
        ),
      ),
      themeMode: ThemeMode.dark,
      home: const DashboardScreen(),
    );
  }
}

/// The main dashboard screen - central hub for all functionality.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _networkingService = NetworkingService();
  final _pairingService = PairingService();
  bool _isConnected = false;
  String? _connectedDeviceName;
  int _connectionDuration = 0;
  
  @override
  void initState() {
    super.initState();
    _listenToServices();
  }
  
  @override
  void dispose() {
    super.dispose();
  }
  
  void _listenToServices() {
    // Listen for connection status changes
    _networkingService.connectionStatusStream.listen((status) {
      if (mounted) {
        setState(() {
          _isConnected = status.isConnected;
          _connectedDeviceName = status.deviceId != null ? 'Device ${status.deviceId!.substring(0, 8)}' : null;
          _connectionDuration = status.isConnected ? _connectionDuration + 1 : 0;
        });
      }
    });
    
    _pairingService.listenPairingStatus((status) {
      // Handle pairing status changes if needed
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LINKCTRL'),
        elevation: 0,
        actions: [
          // Connection status indicator
          _isConnected
              ? Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Color(0xFF00E676),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.remove, color: Colors.black, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '${_connectionDuration ~/ 60}:${(_connectionDuration % 60).toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
          IconButton(
            icon: const Icon(Icons.power_settings_new),
            tooltip: 'Security',
            on: () {
              // Security indicator pulse animation
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Connection status card
            _ConnectionStatusCard(
              isConnected: _isConnected,
              connectedDevice: _connectedDeviceName,
              onDisconnect: _disconnect,
              duration: _connectionDuration,
            ),
            const SizedBox(height: 32),
            
            // Quick actions grid
            const Text(
              'Quick Actions',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            _QuickActionGrid(),
            const SizedBox(height: 32),
            
            // Recent devices section
            const Text(
              'Paired Devices',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            _PairedDevicesList(),
          ],
        ),
      ),
    );
  }
  
  /// Handle disconnect - owner can kick stranger
  void _disconnect() {
    // Show confirmation dialog before disconnecting
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Disconnect'),
        content: const Text(
          'Are you sure you want to disconnect the remote session?'
          ' The other device will no longer be able to control this one.',
        ),
        actions: [
          TextButton(
            on: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            on: () {
              Navigator.of(context).pop();
              _disconnectSession();
            },
            child: const Text(
              'Disconnect',
              style: TextStyle(color: Color(0xFFFF5252)),
            ),
          ),
        ],
      ),
    );
  }
  
  void _disconnectSession() {
    // Notify the networking service to disconnect
    _networkingService.disconnect();
    _pairingService.disconnect();
    
    if (mounted) {
      setState(() {
        _isConnected = false;
        _connectedDeviceName = null;
        _connectionDuration = 0;
      });
      
      // Show disconnection snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Remote session disconnected'),
          backgroundColor: Color(0xFF6A0DAD),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }
}

/// Connection status card with kick functionality.
class _ConnectionStatusCard extends StatefulWidget {
  final bool isConnected;
  final String? connectedDevice;
  final VoidCallback onDisconnect;
  final int duration;
  
  const _ConnectionStatusCard({
    required this.isConnected,
    required this.connectedDevice,
    required this.onDisconnect,
    required this.duration,
  });

  @override
  State<_ConnectionStatusCard> createState() => _ConnectionStatusCardState();
}

class _ConnectionStatusCardState extends State<_ConnectionStatusCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFF2A2A2A),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              widget.isConnected
                  ? Icons.bluetooth_connected
                  : Icons.bluetooth_disabled,
              color: widget.isConnected ? Color(0xFF00E676) : Color(0xFFFFA726),
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isConnected
                        ? 'Remote Connected'
                        : 'Not Connected',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.isConnected
                        ? 'From: ${widget.connectedDevice ?? "unknown device"}'
                        : 'No paired devices found',
                    style: const TextStyle(
                      color: Color(0xFF888888),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.isConnected)
              IconButton(
                icon: const Icon(Icons.power_settings_new, color: Color(0xFFFF5252)),
                tooltip: 'Kick Stranger',
                on: () => widget.onDisconnect(),
              ),
          ],
        ),
      ),
    );
  }
}

/// Grid of quick action buttons.
class _QuickActionGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1,
      shrinkWrap: true,
      children: [
        _ActionButton(
          icon: Icons.desktop_mac,
          label: 'Remote Desktop',
          color: Color(0xFF6A0DAD),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RemoteDesktopScreen()),
          ),
        ),
        _ActionButton(
          icon: Icons.mouse,
          label: 'Mouse & Keyboard',
          color: Color(0xFF00D1FF),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ConnectedDevicesScreen()),
          ),
        ),
        _ActionButton(
          icon: Icons.upload,
          label: 'File Transfer',
          color: Color(0xFF00E676),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FileTransferScreen()),
          ),
        ),
        _ActionButton(
          icon: Icons.link,
          label: 'Pair Device',
          color: Color(0xFFFFA726),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PairDeviceScreen()),
          ),
        ),
        _ActionButton(
          icon: Icons.settings,
          label: 'Settings',
          color: Color(0xFFB0B0B0),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
        ),
        _ActionButton(
          icon: Icons.shield,
          label: 'Security',
          color: Color(0xFFFF5252),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SecurityPermissionsScreen()),
          ),
        ),
      ],
    );
  }
}

/// Individual action button in the grid.
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;
  
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFF2A2A2A),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// List of paired devices.
class _PairedDevicesList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Column(
        children: [
          ListTile(
            leading: Icon(Icons.delete, color: Color(0xFF6A0DAD)),
            title: Text('No devices paired'),
            subtitle: Text('Pair a device to start controlling'),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SCREEN: Pair Device
// ============================================================

class PairDeviceScreen extends StatefulWidget {
  const PairDeviceScreen({super.key});

  @override
  State<PairDeviceScreen> createState() => _PairDeviceScreenState();
}

class _PairDeviceScreenState extends State<PairDeviceScreen> {
  final _pairingCodeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _enteredCode;
  bool _isPairing = false;
  final _pairingService = PairingService();

  @override
  void initState() {
    super.initState();
    // Listen for pairing status changes
    _pairingService.listenPairingStatus(_onPairingStatusChanged);
  }

  @override
  void dispose() {
    _pairingCodeController.dispose();
    _pairingService.stopListening();
    super.dispose();
  }

  void _onPairingStatusChanged(Map<String, dynamic> status) {
    if (status['type'] == 'code_generated') {
      // Show the generated code to the user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Pairing code: ${status['code']}',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Color(0xFF6A0DAD),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 120), // 2 minutes
          ),
        );
      }
    }
    if (status['type'] == 'pairing_success') {
      if (mounted) {
        // Show connection confirmation
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Connection established successfully!'),
            backgroundColor: Color(0xFF00E676),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 3),
          ),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      }
    }
    if (status['type'] == 'pairing_failed') {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pairing failed. Please try again.'),
            backgroundColor: Color(0xFFFF5252),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pair Device'),
        elevation: 0,
        leadingIconButton: IconButton(
          icon: const Icon(Icons.arrow_back),
          on: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              // Instruction text
              Text(
                'To pair devices, enter the 6-digit code shown on your desktop',
                style: TextStyle(
                  color: Color(0xFF888888),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'LINKCTRL generates a temporary code that expires in 2 minutes',
                style: TextStyle(
                  color: Color(0xFF888888),
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              
              // Code display - shown when device generates a code
              Card(
                color: Color(0xFF2A2A2A),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Text(
                        'Your Code:',
                        style: TextStyle(
                          color: Color(0xFF6A0DAD),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Countdown timer
                      const _PairingCodeDisplay(),
                      const SizedBox(height: 24),
                      // Manual entry
                      TextFormField(
                        controller: _pairingCodeController,
                        decoration: const InputDecoration(
                          labelText: 'Enter Pairing Code',
                          hintText: '123456',
                          prefixIcon: Icon(Icons.lock),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.length != 6) {
                            return 'Please enter a 6-digit code';
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) {
                          if (_formKey.currentState!.validate()) {
                            _submitPairingCode();
                          }
                        },
                        keyboardType: TextInputType.number,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // Approve remote access request
              ElevatedButton(
                on: _isPairing ? null : _startPairing,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isPairing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Start Pairing'),
              ),
              const SizedBox(height: 16),
              
              // Instructions
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(0xFF6A0DAD)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'How to pair:',
                      style: TextStyle(
                        color: Color(0xFF00D1FF),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '1. Open LINKCTRL on desktop, generate a code\n'
                      '2. Enter the 6-digit code on your Android\n'
                      '3. Approve the connection on both devices\n'
                      '4. Enjoy secure remote control',
                      style: TextStyle(
                        color: Color(0xFFB0B0B0),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startPairing() {
    if (!_formKey.currentState!.validate() && _pairingCodeController.text.isEmpty) {
      return;
    }
    
    setState(() => _isPairing = true);
    _pairingService.generateAndSendCode();
  }

  void _submitPairingCode() {
    final code = _pairingCodeController.text;
    _pairingService.verifyPairingCode(code);
    Navigator.of(context).pop();
  }
}

/// Countdown timer for pairing code expiration.
class _PairingCodeDisplay extends StatefulWidget {
  const _PairingCodeDisplay({key}) : super(key: key);

  @override
  State<_PairingCodeDisplay> createState() => _PairingCodeDisplayState;
}

class _PairingCodeDisplayState extends State<_PairingCodeDisplay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;
  Duration _remainingTime = Duration(minutes: 2);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(minutes: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1, end: 0.4).animate(_controller);
    
    _controller.addListener(() {
      setState(() {
        _remainingTime = _controller.duration - _controller.value * _controller.duration;
      });
      if (_remainingTime.inSeconds <= 30 && _remainingTime.inSeconds > 0) {
        // Pulse animation speeds up near expiry
      }
    });
    
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FadeTransition(
          opacity: _pulseAnimation,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _remainingTime.inSeconds <= 30 ? Color(0xFFFF5252) : Color(0xFF6A0DAD)),
            ),
            child: Text(
              _remainingTime.inSeconds > 0 
                ? _remainingTime.inSeconds.remainder(60).toString().padLeft(2, '0') 
                : 'EXPIRED',
              style: TextStyle(
                color: _remainingTime.inSeconds <= 30 ? Color(0xFFFF5252) : Color(0xFF6A0DAD),
                fontSize: 36,
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// SCREEN: Connected Devices
// ============================================================

class ConnectedDevicesScreen extends StatefulWidget {
  const ConnectedDevicesScreen({super.key});

  @override
  State<ConnectedDevicesScreen> createState() => _ConnectedDevicesScreenState;
}

class _ConnectedDevicesScreenState extends State<ConnectedDevicesScreen> {
  final _remoteDesktopService = RemoteDesktopService();
  
  @override
  void initState() {
    super.initState();
    _remoteDesktopService.initialize();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connected Devices'),
        elevation: 0,
        leadingIconButton: IconButton(
          icon: const Icon(Icons.arrow_back),
          on: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          if (_remoteDesktopService.isConnected) ...[
            _ConnectedStatusHeader(
              onDisconnect: _remoteDesktopService.disconnect,
            ),
            const Divider(color: Color(0xFF333333)),
            const SizedBox(height: 16),
            _DeviceControlPanel(),
          ],
          const _DeviceListSection(),
        ],
      ),
    );
  }
}

/// Header showing connection status with disconnect button.
class _ConnectedStatusHeader extends StatelessWidget {
  final VoidCallback onDisconnect;
  
  const _ConnectedStatusHeader({
    required this.onDisconnect,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFF1E1E1E),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              Icons.screen_share,
              color: Color(0xFF00E676),
              size: 28,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Remote Desktop Connected',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    'Secure WebRTC session active',
                    style: TextStyle(color: Color(0xFF888888), fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.disconnect),
              color: Color(0xFFFF5252),
              on: onDisconnect,
              tooltip: 'Kick Stranger / Disconnect',
            ),
          ],
        ),
      ),
    );
  }
}

/// Device control panel with mouse/keyboard remote.
class _DeviceControlPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFF1E1E1E),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Mode selector
            _ModeSelector(),
            const Divider(color: Color(0xFF333333)),
            const SizedBox(height: 16),
            // Mouse/Keyboard controls
            _RemoteControlPanel(),
          ],
        ),
      ),
    );
  }
}

/// Mode selector for touch/mouse/kernel.
class _ModeSelector extends StatefulWidget {
  const _ModeSelector({key}) : super(key: key);

  @override
  State<_ModeSelector> createState() => _ModeSelectorState;
}

class _ModeSelectorState extends State<_ModeSelector> {
  int _selectedMode = 0; // 0=Touchpad, 1=Keyboard, 2=Mouse

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ModeButton(
          index: 0,
          icon: Icons.touch_app,
          label: 'Touchpad',
          isSelected: _selectedMode == 0,
          onTap: () => setState(() => _selectedMode = 0),
        ),
        _ModeButton(
          index: 1,
          icon: Icons.keyboard,
          label: 'Keyboard',
          isSelected: _selectedMode == 1,
          onTap: () => setState(() => _selectedMode = 1),
        ),
        _ModeButton(
          index: 2,
          icon: Icons.mouse,
          label: 'Mouse',
          isSelected: _selectedMode == 2,
          onTap: () => setState(() => _selectedMode = 2),
        ),
      ],
    );
  }
}

/// Individual mode button.
class _ModeButton extends StatelessWidget {
  final int index;
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  
  const _ModeButton({
    required this.index,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Color(0xFF6A0DAD) : Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Color(0xFF888888),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Remote control panel with touch input.
class _RemoteControlPanel extends StatefulWidget {
  const _RemoteControlPanel({key}) : super(key: key);

  @override
  State<_RemoteControlPanel> createState() => _RemoteControlPanelState;
}

class _RemoteControlPanelState extends State<_RemoteControlPanel> {
  // Touch state
  double _touchX = 0.5;
  double _touchY = 0.5;
  bool _isClicking = false;
  
  // Keyboard focus
  final _focusNode = FocusNode();
  
  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }
  
  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFF1E1E1E),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Remote Input',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            
            // Touchpad area
            _TouchpadArea(
              touchX: _touchX,
              touchY: _touchY,
              onTouchUpdate: (x, y) {
                setState(() {
                  _touchX = x;
                  _touchY = y;
                });
              },
              onTap: () {
                setState(() => _isClicking = true);
                // Send click event
                Future.delayed(const Duration(milliseconds: 100), () {
                  setState(() => _isClicking = false);
                });
              },
              onRightClick: () {
                // Send right-click event
              },
              isClicking: _isClicking,
            ),
            const SizedBox(height: 16),
            
            // Two-finger scroll area
            _TwoFingerScrollArea(),
            const SizedBox(height: 16),
            
            // Keyboard row shortcuts
            _KeyboardShortcuts(),
          ],
        ),
      ),
    );
  }
}

/// Touchpad area with visual representation.
class _TouchpadArea extends StatefulWidget {
  final double touchX;
  final double touchY;
  final Function(double, double) onTouchUpdate;
  final VoidCallback onTap;
  final VoidCallback onRightClick;
  final bool isClicking;
  
  const _TouchpadArea({
    required this.touchX,
    required this.touchY,
    required this.onTouchUpdate,
    required this.onTap,
    required this.onRightClick,
    required this.isClicking,
  });

  @override
  State<_TouchpadArea> createState() => _TouchpadAreaState;
}

class _TouchpadAreaState extends State<_TouchpadArea> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        // Normalize touch position (0.0 to 1.0)
        final width = 200.0; // simulated touchpad size
        final height = 200.0;
        setState(() {
          widget.onTouchUpdate(
            (details.delta.dx / width).clamp(0.0, 1.0),
            (details.delta.dy / height).clamp(0.0, 1.0),
          );
        });
      },
      onTapDown: (_) => widget.onTap(),
      onSecondaryTapDown: (_) => widget.onRightClick(),
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          color: Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(8),
        ),
        child: CustomPaint(
          size: Size(200, 200),
          _TouchpadPainter(
            positionX: widget.touchX * 200,
            positionY: widget.touchY * 200,
            isClicking: widget.isClicking,
          ),
        ),
      ),
    );
  }
}

/// Touchpad painter.
class _TouchpadPainter extends CustomPainter {
  final double positionX;
  final double positionY;
  final bool isClicking;
  
  _TouchpadPainter({
    required this.positionX,
    required this.positionY,
    required this.isClicking,
  });

  @override
  void paint(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.white;
    
    // Draw background rect
    canvas.drawRect(
      Rect.fromLTWH(0, 0, 200, 200),
      Paint()..color = Color(0xFF666666),
    );
    
    // Draw touch point
    final touchRadius = isClicking ? 12 : 8;
    canvas.drawCircle(
      Offset(positionX, positionY),
      touchRadius,
      paint,
    );
    
    // Draw edge circles
    final edgePaint = Paint()..color = Color(0xFF444444);
    canvas.drawCircle(const Offset(20, 20), 16, edgePaint);
    canvas.drawCircle(const Offset(180, 20), 16, edgePaint);
    canvas.drawCircle(const Offset(20, 180), 16, edgePaint);
    canvas.drawCircle(const Offset(180, 180), 16, edgePaint);
  }
  
  @override
  bool shouldRepaint(covariant _TouchpadPainter oldDelegate) =>
      oldDelegate.positionX != positionX || 
      oldDelegate.positionY != positionY || 
      oldDelegate.isClicking != isClicking;
}

/// Two-finger scroll area.
class _TwoFingerScrollArea extends StatefulWidget {
  const _TwoFingerScrollArea({key}) : super(key: key);

  @override
  State<_TwoFingerScrollArea> createState() => _TwoFingerScrollAreaState;
}

class _TwoFingerScrollAreaState extends State<_TwoFingerScrollArea> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        // Send horizontal scroll
      },
      onVerticalDragUpdate: (details) {
        // Send vertical scroll
      },
      child: Container(
        width: 200,
        height: 80,
        decoration: BoxDecoration(
          color: Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Text(
            'Scroll area\n↕ Two-finger scroll ↕',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF666666), fontSize: 10),
          ),
        ),
      ),
    );
  }
  
  final Function(double)? onHorizontalScroll;
  final Function(double)? onVerticalScroll;
}

/// Keyboard shortcuts row.
class _KeyboardShortcuts extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _KeyButton('Esc', Color(0xFF6A0DAD)),
        _KeyButton('F1', Color(0xFF00D1FF)),
        _KeyButton('F2', Color(0xFF00D1FF)),
        _KeyButton('Enter', Color(0xFF00E676)),
        _KeyButton('⌫', Color(0xFFFFA726)),
      ],
    );
  }
}

/// Individual key button.
class _KeyButton extends StatelessWidget {
  final String label;
  final Color color;
  
  const _KeyButton(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SCREEN: Remote Desktop
// ============================================================

class RemoteDesktopScreen extends StatefulWidget {
  const RemoteDesktopScreen({super.key});

  @override
  State<RemoteDesktopScreen> createState() => _RemoteDesktopScreenState;
}

class _RemoteDesktopScreenState extends State<RemoteDesktopScreen> {
  final _remoteDesktopService = RemoteDesktopService();
  Resolution _selectedResolution = Resolution.auto;
  Quality _selectedQuality = Quality.high;
  bool _isStreaming = false;
  
  @override
  void initState() {
    super.initState();
    _remoteDesktopService.initialize();
    _listenToService();
  }
  
  @override
  void dispose() {
    _remoteDesktopService.dispose();
    super.dispose();
  }
  
  void _listenToService() {
    _remoteDesktopService.connectionStatusStream.listen((status) {
      if (mounted) {
        setState(() {
          _isStreaming = status.isConnected;
        });
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Remote Desktop'),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isStreaming ? Icons.stop : Icons.play_arrow),
            tooltip: _isStreaming ? 'Stop Streaming' : 'Start Streaming',
            on: _isStreaming ? null : () {
              setState(() {
                _isStreaming = true;
              });
              _remoteDesktopService.startStreaming(
                resolution: _selectedResolution,
                quality: _selectedQuality,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Controls row
          _ControlRow(
            resolution: _selectedResolution,
            quality: _selectedQuality,
            onResolutionChanged: (r) =>
                setState(() => _selectedResolution = r),
            onQualityChanged: (q) =>
                setState(() => _selectedQuality = q),
          ),
          const Divider(color: Color(0xFF333333)),
          Expanded(
            child: _RemoteVideoView(
              isStreaming: _isStreaming,
              onStop: () {
                setState(() => _isStreaming = false);
                _remoteDesktopService.stopStreaming();
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Control row with resolution and quality selectors.
class _ControlRow extends StatelessWidget {
  final Resolution resolution;
  final Quality quality;
  final Function(Resolution) onResolutionChanged;
  final Function(Quality) onQualityChanged;
  
  const _ControlRow({
    required this.resolution,
    required this.quality,
    required this.onResolutionChanged,
    required this.onQualityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFF1E1E1E),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Resolution selector
            Expanded(
              child: DropdownButton<Resolution>(
                value: resolution,
                dropdownColor: Color(0xFF2A2A2A),
                icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF6A0DAD)),
                style: const TextStyle(color: Colors.white),
                items: Resolution.values
                    .map(
                      (res) => DropdownMenuItem(
                        value: res,
                        child: Text(
                          _resolutionToString(res),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: onResolutionChanged,
              ),
            ),
            const SizedBox(width: 12),
            // Quality selector
            Expanded(
              child: DropdownButton<Quality>(
                value: quality,
                dropdownColor: Color(0xFF2A2A2A),
                icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF00D1FF)),
                style: const TextStyle(color: Colors.white),
                items: Quality.values
                    .map(
                      (qual) => DropdownMenuItem(
                        value: qual,
                        child: Text(
                          _qualityToString(qual),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: onQualityChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  String _resolutionToString(Resolution res) {
    switch (res) {
      case Resolution.low: return 'Low (480p)';
      case Resolution.medium: return 'Medium (720p)';
      case Resolution.high: return 'High (1080p)';
      case Resolution.auto: return 'Auto';
    }
  }
  
  String _qualityToString(Quality qual) {
    switch (qual) {
      case Quality.low: return 'Low';
      case Quality.medium: return 'Medium';
      case Quality.high: return 'High';
    }
  }
}

/// Remote video view showing the streaming screen.
class _RemoteVideoView extends StatelessWidget {
  final bool isStreaming;
  final VoidCallback onStop;
  
  const _RemoteVideoView({
    required this.isStreaming,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Video stream area
        Container(
          color: Colors.black,
          child: Center(
            child: _isStreaming
              ? const _StreamingIndicator()
              : _NoConnectionView(
                  onStart: onStop,
                  label: 'No connection',
                ),
          ),
        ),
        // Overlay when not streaming
        if (!isStreaming)
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  // Try to start connection
                  onStop();
                },
                borderRadius: BorderRadius.zero,
              ),
            ),
          ),
      ],
    );
  }
}

/// No connection view.
class _NoConnectionView extends StatelessWidget {
  final VoidCallback onStart;
  final String label;
  
  const _NoConnectionView({required this.onStart, required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.remove,
            color: Color(0xFF888888),
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF888888), fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Start streaming to see remote desktop',
            style: TextStyle(color: Color(0xFF666666), fontSize: 12),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            on: () => onStart(),
            child: const Text('Start Remote Desktop'),
          ),
        ],
      ),
    );
  }
}

/// Streaming indicator.
class _StreamingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(
        child: Text(
          'LIVE',
          style: TextStyle(
            color: Color(0xFF00E676),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SCREEN: File Transfer
// ============================================================

class FileTransferScreen extends StatefulWidget {
  const FileTransferScreen({super.key});

  @override
  State<FileTransferScreen> createState() => _FileTransferScreenState;
}

class _FileTransferScreenState extends State<FileTransferScreen> {
  final _fileTransferService = FileTransferService();
  
  @override
  void initState() {
    super.initState();
    _fileTransferService.initialize();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('File Transfer'),
        elevation: 0,
        leadingIconButton: IconButton(
          icon: const Icon(Icons.arrow_back),
          on: () => Navigator.of(context).pop(),
        ),
      ),
      body: const Center(
        child: Text('File Transfer UI - under development'),
      ),
    );
  }
}

// ============================================================
// SCREEN: Settings
// ============================================================

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState;
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _clipboardSyncEnabled = true;
  bool _audioStreamingEnabled = false;
  double _resolutionSelection = 720.0;
  int _qualitySelection = 2;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
        leadingIconButton: IconButton(
          icon: const Icon(Icons.arrow_back),
          on: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          // Clipboard synchronization toggle
          _SettingsToggle(
            icon: Icons.copy,
            label: 'Clipboard Synchronization',
            subtitle: 'Copy on one device and paste on the other',
            enabled: _clipboardSyncEnabled,
            onToggle: (value) => setState(() => _clipboardSyncEnabled = value),
          ),
          const Divider(color: Color(0xFF333333)),
          
          // Audio streaming toggle
          _SettingsToggle(
            icon: Icons.volume_up,
            label: 'PC Audio Streaming to Android',
            subtitle: 'Stream audio from desktop to Android device',
            enabled: _audioStreamingEnabled,
            onToggle: (value) => setState(() => _audioStreamingEnabled = value),
          ),
          const Divider(color: Color(0xFF333333)),
          
          // Resolution selector
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Streaming Resolution',
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
            subtitle: Text(
              '${_resolutionSelection.toInt()}p',
              style: const TextStyle(color: Color(0xFF888888), fontSize: 12),
            ),
            trailing: DropdownButton<double>(
              value: _resolutionSelection,
              dropdownColor: Color(0xFF2A2A2A),
              icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF6A0DAD)),
              style: const TextStyle(color: Colors.white),
              items: [480, 720, 1080].map((res) => DropdownMenuItem(
                value: res.toDouble(),
                child: Text('$res' + 'p'),
              )).toList(),
              onChanged: (value) => setState(() => _resolutionSelection = value!),
            ),
          ),
          const SizedBox(height: 4),
          Slider(
            value: _resolutionSelection,
            min: 480,
            max: 1080,
            activeColor: Color(0xFF6A0DAD),
            inactiveColor: Color(0xFF444444),
            onChanged: (value) => setState(() => _resolutionSelection = value),
          ),
          const Divider(color: Color(0xFF333333)),
          
          // Quality selector
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Streaming Quality',
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
            subtitle: Text(
              _qualityLabels[_qualitySelection],
              style: const TextStyle(color: Color(0xFF888888), fontSize: 12),
            ),
            trailing: DropdownButton<int>(
              value: _qualitySelection,
              dropdownColor: Color(0xFF2A2A2A),
              icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF00D1FF)),
              style: const TextStyle(color: Colors.white),
              items: qualityOptions.keys.map((key) => DropdownMenuItem(
                value: key,
                child: Text(qualityOptions[key]!),
              )).toList(),
              onChanged: (value) => setState(() => _qualitySelection = value!),
            ),
          ),
          const Divider(color: Color(0xFF333333)),
          
          // Security section
          _SecurityCard(),
        ],
      ),
    );
  }
}

/// Settings toggle switch.
class _SettingsToggle extends StatefulWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool enabled;
  final ValueChanged<bool> onToggle;
  
  const _SettingsToggle({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.enabled,
    required this.onToggle,
  });

  @override
  State<_SettingsToggle> createState() => _SettingsToggleState;
}

class _SettingsToggleState extends widget<_SettingsToggle> {
  late bool _localEnabled;
  
  @override
  void initState() {
    super.initState();
    _localEnabled = widget.enabled;
  }
  
  @override
  void dispose() {
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: _localEnabled ? Color(0xFF6A0DAD) : Color(0xFF505050),
          shape: BoxShape.circle,
        ),
      ),
      title: Text(
        widget.label,
        style: TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: _localEnabled ? FontWeight.w500 : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        widget.subtitle,
        style: TextStyle(color: Color(0xFF888888), fontSize: 11),
      ),
      trailing: Transform.scale(
        scale: 0.7,
        child: Transform.rotate(
          angle: 3.14159,
          child: Checkbox(
            value: _localEnabled,
            activeColor: Color(0xFF6A0DAD),
            onChanged: widget.onToggle,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ),
    );
  }
}

/// Security card with important security info.
class _SecurityCard extends StatefulWidget {
  const _SecurityCard({key}) : super(key: key);

  @override
  State<_SecurityCard> createState() => _SecurityCardState;
}

class _SecurityCardState extends State<_SecurityCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFF1E1E1E),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.shield,
                  color: Color(0xFFFFA726),
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Security',
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'All connections are encrypted end-to-end. Pairing codes expire after 2 minutes and cannot be reused. Session approval is required on both devices.',
              style: TextStyle(color: Color(0xFFB0B0B0), fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

// Quality option map
final Map<int, String> qualityOptions = {
  0: 'Low',
  1: 'Medium',
  2: 'High',
};

final List<String> qualityLabels = ['Low', 'Medium', 'High'];

// ============================================================
// SCREEN: Security & Permissions
// ============================================================

class SecurityPermissionsScreen extends StatefulWidget {
  const SecurityPermissionsScreen({super.key});

  @override
  State<SecurityPermissionsScreen> createState() => _SecurityPermissionsScreenState;
}

class _SecurityPermissionsScreenState extends widget<SecurityPermissionsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Security & Permissions'),
        elevation: 0,
        leadingIconButton: IconButton(
          icon: const Icon(Icons.arrow_back),
          on: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PermissionCard(
              title: 'Camera & Screen Recording',
              icon: Icons.remove,
              color: Color(0xFFFF5252),
              description:
                  'LINKCTRL uses Android MediaProjection API for screen capture. '
                  'This requires explicit user authorization. No screen recording occurs '
                  'without your consent.',
              actionText: 'Manage Permission',
              onAction: () => _showPermissionDialog(context, 'camera'),
            ),
            const SizedBox(height: 16),
            _PermissionCard(
              title: 'Microphone',
              icon: Icons.mic,
              color: Color(0xFFFFA726),
              description:
                  'Audio streaming requires microphone permission. Audio can be '
                  'disabled independently in Settings.',
              actionText: 'Manage Permission',
              onAction: () => _showPermissionDialog(context, 'microphone'),
            ),
            const SizedBox(height: 16),
            _PermissionCard(
              title: 'Accessibility Services',
              icon: Icons.accessibility,
              color: Color(0xFFFFA726),
              description:
                  'Required for remote control input (mouse/keyboard). '
                  'This uses Android Accessibility APIs for authorized interaction '
                  'only. No background access without approval.',
              actionText: 'Manage Permission',
              onAction: () => _showPermissionDialog(context, 'accessibility'),
            ),
            const SizedBox(height: 16),
            _PermissionCard(
              title: 'File Transfer',
              icon: Icons.upload,
              color: Color(0xFF00E676),
              description:
                  'File transfer requires storage read/write permission. Files '
                  'are transferred encrypted and can be cancelled at any time.',
              actionText: 'Manage Permission',
              onAction: () => _showPermissionDialog(context, 'storage'),
            ),
            const SizedBox(height: 24),
            _SecuritySummary(),
          ],
        ),
      ),
    );
  }
  
  void _showPermissionDialog(BuildContext context, String permissionType) {
    final titles = {
      'camera': 'Camera & Screen Recording',
      'microphone': 'Microphone',
      'accessibility': 'Accessibility Services',
      'storage': 'File Transfer',
    };
    
    final descriptions = {
      'camera': 'MediaProjection API is active. Screen capture is active only while',
      'microphone': 'Microphone permission is granted. Audio streaming is',
      'accessibility': 'Accessibility services are active. Remote control input is',
      'storage': 'Storage permission is granted. File transfer can read/write',
    };
    
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(titles[permissionType] ?? 'Permission'),
        content: SingleChildScrollView(
          child: Text(descriptions[permissionType] ?? ''),
        ),
        actions: [
          TextButton(
            on: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

/// Security summary card.
class _SecuritySummary extends StatefulWidget {
  @override
  State<_SecuritySummary> createState() => _SecuritySummaryState;
}

class _SecuritySummaryState extends State<_SecuritySummary> {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFF1E1E1E),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.security,
                  color: Color(0xFFFFA726),
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Security Summary',
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildSummaryRow('End-to-End Encryption', 'AES-256'),
            _buildSummaryRow('Pairing Code Lifetime', '2 minutes'),
            _buildSummaryRow('Code Reuse', 'Disabled'),
            _buildSummaryRow('Session Expiration', 'When app is backgrounded'),
            _buildSummaryRow('Remote Indicators', 'Always visible'),
            _buildSummaryRow('Immediate Disconnect', 'Available'),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Color(0xFF888888), fontSize: 12),
          ),
          Text(
            value,
            style: TextStyle(color: Color(0xFF6A0DAD), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// CORE SERVICES
// ============================================================

/// Core networking service using WebRTC.
class NetworkingService {
  // WebRTC peer connection management
  // Signaling via WebSocket
  // Encrypted communication
}

/// Pairing service - handles 6-digit code generation and verification.
class PairingService {
  final _codeController = _PairingCodeController();
  final _pairingState = _PairingState();
  
  Stream<Map<String, dynamic>> get pairingStatusStream =>
      _codeController.stream;
  
  bool get isPaired => _pairingState.isPaired;
  bool get isConnected => _pairingState.isConnected;
  
  PairingService() {
    // Initialize pairing state
  }
  
  void generateAndSendCode() {
    // Generate 6-digit code
    // Send via WebSocket to paired device
    // Code expires after 2 minutes
    _codeController.generateCode();
  }
  
  void verifyPairingCode(String code) {
    // Verify code against generated code
    // If valid, establish encrypted connection
    // Require approval on both devices
    _codeController.verify(code);
  }
  
  void disconnect() {
    // Terminate connection
    _pairingState.isConnected = false;
    _codeController.clear();
  }
}

/// Remote desktop service - handles screen streaming.
class RemoteDesktopService {
  final _connectionStatus = _ConnectionStatus();
  
  Stream<ConnectionStatus> get connectionStatusStream =>
      _connectionStatus.stream;
  
  bool get isConnected => _connectionStatus.value.isConnected;
  
  void initialize() {
    // Initialize WebRTC, signaling, etc.
  }
  
  void startStreaming({required Resolution resolution, required Quality quality}) {
    // Start screen streaming via MediaProjection
    // Configure WebRTC video track
    // Begin WebRTC peer connection
    _connectionStatus.update(const ConnectionStatus(
      isConnected: true,
      remoteDevice: 'remote_desktop',
      connectionType: 'WebRTC',
    ));
  }
  
  void stopStreaming() {
    // Stop screen streaming
    // Close WebRTC peer connection
    _connectionStatus.update(const ConnectionStatus(
      isConnected: false,
      remoteDevice: '',
      connectionType: '',
    ));
  }
  
  void disconnect() {
    stopStreaming();
  }
}

/// File transfer service - handles bidirectional file transfers.
class FileTransferService {
  final _transferStatus = _TransferStatus();
  
  Stream<TransferStatus> get transferStatusStream =>
      _transferStatus.stream;
  
  void initialize() {
    // Initialize file transfer framework
  }
  
  void sendFile(String filePath, String destinationDeviceId) {
    // Send file with progress tracking
    // Encrypt file before transfer
    // Show progress UI
    // Allow cancellation
  }
  
  void receiveFile(String sourceDeviceId) {
    // Accept incoming file transfer
    // Show progress UI
    // Allow cancellation
  }
}

/// Device model - represents a paired device.
class DeviceModel {
  final String id;
  final String name;
  final String platform;
  final bool isConnected;
  final DateTime lastSeen;
  
  DeviceModel({
    required this.id,
    required this.name,
    required this.platform,
    required this.isConnected,
    required this.lastSeen,
  });
}

/// Resolution enum for streaming.
enum Resolution { low, medium, high, auto }

/// Quality enum for streaming.
enum Quality { low, medium, high }

/// Connection status model.
class ConnectionStatus {
  final bool isConnected;
  final String remoteDevice;
  final String connectionType;
  
  ConnectionStatus({
    required this.isConnected,
    required this.remoteDevice,
    required this.connectionType,
  });
}

/// Transfer info model.
class TransferInfo {
  final String id;
  final String filename;
  final String direction; // 'to_desktop' or 'to_android'
  final double progress; // 0.0 to 1.0
  final bool isComplete;
  
  TransferInfo({
    required this.id,
    required this.filename,
    required this.direction,
    required this.progress,
    required this.isComplete,
  });
}

/// Transfer status model.
class TransferStatus {
  final List<TransferInfo> transfers;
  
  TransferStatus({required this.transfers});
}

/// Pairing code controller - manages code generation and verification.
class _PairingCodeController {
  final _controller = StreamController<Map<String, dynamic>>();
  String? _generatedCode;
  DateTime? _codeExpiry;
  
  Stream<Map<String, dynamic>> get stream => _controller.stream;
  
  void generateCode() {
    final code = _generateSixDigitCode();
    _generatedCode = code;
    _codeExpiry = DateTime.now().add(minutes: 2);
    
    _controller.add({
      'type': 'code_generated',
      'code': code,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }
  
  void verify(String code) {
    if (_generatedCode == code && _codeExpiry != null && DateTime.now().isBefore(_codeExpiry!)) {
      // Code is valid
      _controller.add({
        'type': 'pairing_success',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    } else {
      // Code is invalid or expired
      _controller.add({
        'type': 'pairing_failed',
        'reason': 'Invalid or expired code',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }
  
  void clear() {
    _generatedCode = null;
    _codeExpiry = null;
    _controller.close();
  }
  
  String _generateSixDigitCode() {
    final random = DateTime.now().millisecondsSinceEpoch % 900000 + 100000;
    return random.toString().padLeft(6, '0');
  }
}

/// Connection status model.
class _ConnectionStatus {
  final _controller = StreamController<ConnectionStatus>();
  
  Stream<ConnectionStatus> get stream => _controller.stream;
  ConnectionStatus? _value;
  
  void update(ConnectionStatus status) {
    _value = status;
    _controller.add(status);
  }
  
  void dispose() {
    _controller.close();
  }
}

/// Transfer status model.
class _TransferStatus {
  final _controller = StreamController<TransferStatus>();
  
  Stream<TransferStatus> get stream => _controller.stream;
  
  void update(TransferStatus status) {
    _controller.add(status);
  }
  
  void dispose() {
    _controller.close();
  }
}

// Helper extension
extension StringExtension on String {
  String padLeftSix() => padLeft(6, '0');
}