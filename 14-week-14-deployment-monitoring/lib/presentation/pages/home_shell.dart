import 'package:material_ui/material_ui.dart';

import '../../core/release_version.dart';
import '../../domain/telemetry_controller.dart';
import '../theme/palette.dart';
import '../widgets/candidate_tab.dart';
import '../widgets/release_header.dart';
import '../widgets/telemetry_tab.dart';
import '../widgets/triage_tab.dart';

/// Kerangka utama: header, tiga tab, dan navigation bar bawah.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.telemetry});

  final TelemetryController telemetry;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ReleaseHeader(version: currentCandidate),
            Expanded(
              child: IndexedStack(
                index: _tabIndex,
                children: [
                  const CandidateTab(),
                  TelemetryTab(telemetry: widget.telemetry),
                  TriageTab(telemetry: widget.telemetry),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Palette.surface,
          border: Border(top: BorderSide(color: Palette.line)),
        ),
        child: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (value) => setState(() => _tabIndex = value),
          destinations: const [
            NavigationDestination(
              key: Key('nav-candidate'),
              icon: Icon(Icons.rocket_launch_outlined),
              selectedIcon: Icon(Icons.rocket_launch_rounded),
              label: 'Kandidat',
            ),
            NavigationDestination(
              key: Key('nav-telemetry'),
              icon: Icon(Icons.sensors_outlined),
              selectedIcon: Icon(Icons.sensors_rounded),
              label: 'Telemetri',
            ),
            NavigationDestination(
              key: Key('nav-triage'),
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check_rounded),
              label: 'Triage',
            ),
          ],
        ),
      ),
    );
  }
}
