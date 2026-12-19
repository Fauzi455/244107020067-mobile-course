import 'package:material_ui/material_ui.dart';

import '../../core/version_info.dart';
import '../../domain/pipeline.dart';
import '../../domain/pipeline_controller.dart';
import '../theme/palette.dart';

/// Tab pertama: ringkasan rilis dan simulasi enam tahap pipeline.
class PipelineTab extends StatelessWidget {
  const PipelineTab({
    super.key,
    required this.controller,
    required this.version,
  });

  final PipelineController controller;
  final VersionInfo version;

  @override
  Widget build(BuildContext context) {
    final phase = controller.phase;
    final canReset = phase != PipelinePhase.ready && !controller.isRunning;

    return SingleChildScrollView(
      key: const Key('pipeline-list'),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ReleaseHero(controller: controller, version: version),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                'Tahapan pipeline',
                style: TextStyle(
                  color: Palette.ink,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${controller.stages.length} tahap',
                  style: const TextStyle(
                    color: Palette.teal,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              if (canReset)
                TextButton.icon(
                  key: const Key('reset-pipeline-button'),
                  onPressed: controller.reset,
                  style: TextButton.styleFrom(
                    foregroundColor: Palette.slate,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 15),
                  label: const Text('Reset'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (final stage in controller.stages)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _StageTile(stage: stage),
            ),
        ],
      ),
    );
  }
}

class _ReleaseHero extends StatelessWidget {
  const _ReleaseHero({required this.controller, required this.version});

  final PipelineController controller;
  final VersionInfo version;

  @override
  Widget build(BuildContext context) {
    final phase = controller.phase;
    final isRunning = controller.isRunning;
    final accent = switch (phase) {
      PipelinePhase.failed => const Color(0xFFF87171),
      PipelinePhase.passed => const Color(0xFF34D399),
      _ => Palette.cyanBright,
    };

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF155E75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'VERSI RILIS',
                      style: TextStyle(
                        color: Color(0xFFA5D8E6),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      version.versionName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'build ${version.build} · tag ${version.tag} · branch main',
                      style: const TextStyle(
                        color: Color(0xFFB8DCE6),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                child: const Icon(
                  Icons.rocket_launch_rounded,
                  color: Color(0xFF67E8F9),
                  size: 27,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: controller.progress,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.14),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.statusHeadline,
                      key: const Key('pipeline-status-headline'),
                      style: TextStyle(
                        color: accent,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      controller.statusDetail,
                      style: const TextStyle(
                        color: Color(0xFFB8DCE6),
                        fontSize: 10.8,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                key: const Key('run-pipeline-button'),
                onPressed: isRunning ? null : () => controller.run(),
                style: FilledButton.styleFrom(
                  backgroundColor: Palette.cyanBright,
                  foregroundColor: const Color(0xFF083344),
                  disabledBackgroundColor: Colors.white.withValues(alpha: 0.18),
                  disabledForegroundColor: Colors.white70,
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: isRunning
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white70,
                        ),
                      )
                    : const Icon(Icons.play_arrow_rounded, size: 18),
                label: Text(isRunning ? 'Berjalan' : 'Jalankan'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile({required this.stage});

  final PipelineStage stage;

  @override
  Widget build(BuildContext context) {
    final colors = _StageColors.forStatus(stage.status);

    return Container(
      key: Key('stage-${stage.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: colors.soft,
              shape: BoxShape.circle,
            ),
            child: _StatusIcon(status: stage.status, color: colors.strong),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        stage.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Palette.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.soft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        stage.status.label,
                        style: TextStyle(
                          color: colors.strong,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  stage.command,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Palette.muted,
                    fontSize: 10,
                    fontFamily: 'monospace',
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _durationLabel(stage),
            style: TextStyle(
              color: colors.strong,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  String _durationLabel(PipelineStage stage) {
    return switch (stage.status) {
      StageStatus.pending => '—',
      StageStatus.running => '···',
      StageStatus.passed || StageStatus.failed =>
        '${(stage.durationMs / 1000).toStringAsFixed(1)} dtk',
    };
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status, required this.color});

  final StageStatus status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: switch (status) {
        StageStatus.pending => Icon(
          Icons.radio_button_unchecked_rounded,
          size: 17,
          color: color,
        ),
        StageStatus.running => SizedBox(
          width: 15,
          height: 15,
          child: CircularProgressIndicator(strokeWidth: 2, color: color),
        ),
        StageStatus.passed => Icon(Icons.check_rounded, size: 19, color: color),
        StageStatus.failed => Icon(Icons.close_rounded, size: 19, color: color),
      },
    );
  }
}

class _StageColors {
  const _StageColors({
    required this.strong,
    required this.soft,
    required this.border,
  });

  final Color strong;
  final Color soft;
  final Color border;

  factory _StageColors.forStatus(StageStatus status) {
    return switch (status) {
      StageStatus.pending => const _StageColors(
        strong: Palette.muted,
        soft: Color(0xFFF1F5F9),
        border: Palette.line,
      ),
      StageStatus.running => const _StageColors(
        strong: Palette.teal,
        soft: Color(0xFFCFFAFE),
        border: Color(0xFF67E8F9),
      ),
      StageStatus.passed => const _StageColors(
        strong: Palette.success,
        soft: Palette.successSoft,
        border: Color(0xFFA7F3D0),
      ),
      StageStatus.failed => const _StageColors(
        strong: Palette.danger,
        soft: Palette.dangerSoft,
        border: Color(0xFFFCA5A5),
      ),
    };
  }
}
