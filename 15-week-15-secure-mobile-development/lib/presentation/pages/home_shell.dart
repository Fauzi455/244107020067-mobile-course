import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/app_config.dart';
import '../../core/screen_guard.dart';
import '../../data/session_vault.dart';
import '../../domain/log_console_controller.dart';
import '../../domain/session_controller.dart';
import '../theme/palette.dart';
import '../widgets/beranda_tab.dart';
import '../widgets/hardening_tab.dart';
import '../widgets/log_tab.dart';
import '../widgets/session_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.vault,
    required this.screenGuard,
    required this.config,
    this.clock,
    this.random,
  });

  final SessionVault vault;
  final ScreenGuard screenGuard;
  final AppConfig config;
  final DateTime Function()? clock;
  final Random? random;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final SessionController _session;
  late final LogConsoleController _logs;
  int _tabIndex = 0;
  bool _secureScreenActive = false;

  @override
  void initState() {
    super.initState();
    _session = SessionController(
      vault: widget.vault,
      clock: widget.clock,
      random: widget.random,
    );
    _logs = LogConsoleController();
    unawaited(_session.initialize());
  }

  @override
  void dispose() {
    unawaited(widget.screenGuard.disable());
    _session.dispose();
    _logs.dispose();
    super.dispose();
  }

  Future<void> _selectTab(int index) async {
    if (index == _tabIndex) {
      return;
    }
    final wasSession = _tabIndex == 1;
    final willSession = index == 1;
    setState(() => _tabIndex = index);
    if (willSession) {
      await widget.screenGuard.enable();
      if (mounted) {
        setState(() => _secureScreenActive = widget.screenGuard.isSupported);
      }
    } else if (wasSession) {
      await widget.screenGuard.disable();
      if (mounted) {
        setState(() => _secureScreenActive = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: [
          BerandaTab(
            config: widget.config,
            deviceSecureStorage: widget.vault.kind == 'secure',
          ),
          SessionTab(
            controller: _session,
            screenGuard: widget.screenGuard,
            secureScreenActive: _secureScreenActive,
          ),
          LogTab(controller: _logs),
          HardeningTab(config: widget.config),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AmanahColors.inkSoft,
          border: Border(top: BorderSide(color: AmanahColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: _selectTab,
          destinations: const [
            NavigationDestination(
              key: Key('nav-home'),
              icon: Icon(Icons.shield_outlined),
              selectedIcon: Icon(Icons.shield_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              key: Key('nav-session'),
              icon: Icon(Icons.key_outlined),
              selectedIcon: Icon(Icons.key_rounded),
              label: 'Sesi',
            ),
            NavigationDestination(
              key: Key('nav-log'),
              icon: Icon(Icons.article_outlined),
              selectedIcon: Icon(Icons.article_rounded),
              label: 'Log',
            ),
            NavigationDestination(
              key: Key('nav-hardening'),
              icon: Icon(Icons.verified_user_outlined),
              selectedIcon: Icon(Icons.verified_user_rounded),
              label: 'Hardening',
            ),
          ],
        ),
      ),
    );
  }
}
