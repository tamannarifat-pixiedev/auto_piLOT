import 'package:flutter/material.dart';
import 'models/models.dart';
import 'screens/agent_screen.dart';
import 'screens/automate_screen.dart';
import 'screens/home_screen.dart';
import 'screens/ua_pool_screen.dart';
import 'screens/vpn_screen.dart';
import 'state/autopilot_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AutoPilotApp());
}

class AutoPilotApp extends StatefulWidget {
  const AutoPilotApp({super.key});

  @override
  State<AutoPilotApp> createState() => _AutoPilotAppState();
}

class _AutoPilotAppState extends State<AutoPilotApp> {
  final AutoPilotController _controller = AutoPilotController();

  @override
  void initState() {
    super.initState();
    _controller.load();
    _controller.addListener(_onStateChanged);
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seed = const Color(0xFF1D4ED8);
    return MaterialApp(
      title: 'AutoPilot',
      debugShowCheckedModeBanner: false,
      themeMode: _controller.darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: seed, useMaterial3: true, brightness: Brightness.light),
      darkTheme: ThemeData(colorSchemeSeed: seed, useMaterial3: true, brightness: Brightness.dark),
      home: _MainShell(c: _controller),
    );
  }
}

class _MainShell extends StatelessWidget {
  const _MainShell({required this.c});
  final AutoPilotController c;

  @override
  Widget build(BuildContext context) {
    final msg = c.lastMessage;
    if (msg != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (c.lastMessage == msg) {
          c.lastMessage = null;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
        }
      });
    }

    final body = switch (c.currentTab) {
      BottomTab.home => HomeScreen(c: c),
      BottomTab.agent => AgentScreen(c: c),
      BottomTab.automate => AutomateScreen(c: c),
      BottomTab.uaPool => UaPoolScreen(c: c),
      BottomTab.vpn => VpnScreen(c: c),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('AutoPilot'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            icon: Icon(c.darkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: c.toggleDarkMode,
          ),
        ],
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: c.currentTab.index,
        onDestinationSelected: (idx) => c.selectTab(BottomTab.values[idx]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.layers_outlined), selectedIcon: Icon(Icons.layers), label: 'Agent'),
          NavigationDestination(icon: Icon(Icons.bolt_outlined), selectedIcon: Icon(Icons.bolt), label: 'Automate'),
          NavigationDestination(icon: Icon(Icons.devices_other_outlined), selectedIcon: Icon(Icons.devices_other), label: 'UA Pool'),
          NavigationDestination(icon: Icon(Icons.shield_outlined), selectedIcon: Icon(Icons.shield), label: 'VPN'),
        ],
      ),
    );
  }
}
