import 'package:material_ui/material_ui.dart';

import '../../core/version_info.dart';
import '../../domain/pipeline_controller.dart';
import '../widgets/artifacts_tab.dart';
import '../widgets/pipeline_tab.dart';
import '../widgets/release_header.dart';
import '../widgets/release_tab.dart';

/// Layar utama Rilis Board dengan tiga tab.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.pipelineController});

  /// Controller opsional; bila diisi, pemilik controller adalah pemanggil.
  final PipelineController? pipelineController;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final PipelineController _pipeline;
  late final bool _ownsPipeline;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsPipeline = widget.pipelineController == null;
    _pipeline = widget.pipelineController ?? PipelineController();
  }

  @override
  void dispose() {
    if (_ownsPipeline) {
      _pipeline.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pipeline,
      builder: (context, _) {
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const ReleaseHeader(version: currentRelease),
                Expanded(
                  child: IndexedStack(
                    index: _tabIndex,
                    children: [
                      PipelineTab(
                        controller: _pipeline,
                        version: currentRelease,
                      ),
                      const ArtifactsTab(),
                      const ReleaseTab(version: currentRelease),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (index) {
              setState(() => _tabIndex = index);
            },
            destinations: const [
              NavigationDestination(
                key: Key('nav-pipeline'),
                icon: Icon(Icons.account_tree_outlined),
                selectedIcon: Icon(Icons.account_tree_rounded),
                label: 'Pipeline',
              ),
              NavigationDestination(
                key: Key('nav-artifacts'),
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2_rounded),
                label: 'Artefak',
              ),
              NavigationDestination(
                key: Key('nav-release'),
                icon: Icon(Icons.verified_outlined),
                selectedIcon: Icon(Icons.verified_rounded),
                label: 'Rilis',
              ),
            ],
          ),
        );
      },
    );
  }
}
