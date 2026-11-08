import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/repositories/config_repository.dart';
import '../models/app_config.dart';
import '../theme/app_theme.dart';
import 'app_button.dart';

/// Checks the installed version against `app_config` once per launch
/// (BACKEND.md §7.4) and overlays [child]:
///   - below `min_supported_version` → blocking "Update required" screen
///   - below `latest_version`        → dismissible "Update available" card
///   - `maintenance_message` set     → dismissible notice
///
/// If the check fails (offline, server down) the app is NOT blocked — a
/// student without data must still be able to use what's cached.
class UpdateGate extends StatefulWidget {
  const UpdateGate({super.key, required this.child, this.currentVersion});

  final Widget child;

  /// Override for tests; defaults to the installed app's version.
  final Future<String> Function()? currentVersion;

  @override
  State<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends State<UpdateGate> {
  AppConfig? _config;
  UpdateStatus _status = UpdateStatus.upToDate;
  bool _updateDismissed = false;
  bool _noticeDismissed = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    try {
      final repo = context.read<ConfigRepository>();
      final (config, version) = await (repo.appConfig(), _readVersion()).wait;
      if (!mounted) return;
      setState(() {
        _config = config;
        _status = updateStatusFor(version, config);
      });
    } on Object catch (e) {
      // Not reported as an error on purpose: being offline is normal here.
      debugPrint('UpdateGate: version check skipped ($e)');
    }
  }

  Future<String> _readVersion() async =>
      widget.currentVersion != null ? widget.currentVersion!() : (await PackageInfo.fromPlatform()).version;

  Future<void> _openDownload() async {
    final url = _config?.downloadUrl;
    if (url == null) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final config = _config;
    final notice = config?.maintenanceMessage;
    return Stack(
      children: [
        widget.child,
        if (_status == UpdateStatus.updateRequired && config != null)
          Positioned.fill(child: _UpdateRequiredScreen(config: config, onDownload: _openDownload))
        else ...[
          if (notice != null && notice.trim().isNotEmpty && !_noticeDismissed)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _NoticeCard(message: notice, onDismiss: () => setState(() => _noticeDismissed = true)),
            ),
          if (_status == UpdateStatus.updateAvailable && config != null && !_updateDismissed)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _UpdateAvailableCard(
                config: config,
                onUpdate: config.downloadUrl == null ? null : _openDownload,
                onLater: () => setState(() => _updateDismissed = true),
              ),
            ),
        ],
      ],
    );
  }
}

class _UpdateRequiredScreen extends StatelessWidget {
  const _UpdateRequiredScreen({required this.config, required this.onDownload});

  final AppConfig config;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return Material(
      color: colors.bg,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.system_update_rounded, size: 56, color: colors.blueLight),
              const SizedBox(height: 18),
              Text(
                'Update required',
                textAlign: TextAlign.center,
                style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xl, color: colors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'This version of aCICStance is no longer supported. '
                'Install version ${config.latestVersion} to continue.',
                textAlign: TextAlign.center,
                style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary)
                    .copyWith(height: 1.5),
              ),
              const SizedBox(height: 24),
              if (config.downloadUrl != null)
                AppButton(label: 'Download update', onPressed: onDownload)
              else
                Text(
                  'Ask a CICS officer for the latest version.',
                  textAlign: TextAlign.center,
                  style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: colors.textTertiary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpdateAvailableCard extends StatelessWidget {
  const _UpdateAvailableCard({required this.config, required this.onUpdate, required this.onLater});

  final AppConfig config;
  final VoidCallback? onUpdate;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    return SafeArea(
      top: false,
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          margin: EdgeInsets.all(AppSpacing.lg),
          padding: EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.lg),
            boxShadow: theme.shadows.card,
          ),
          child: Row(
            children: [
              Icon(Icons.system_update_rounded, color: colors.blueLight),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Version ${config.latestVersion} is available.',
                  style: AppFont.interSemiBold(fontSize: AppFontSize.base, color: colors.textPrimary),
                ),
              ),
              TextButton(onPressed: onLater, child: const Text('Later')),
              if (onUpdate != null) TextButton(onPressed: onUpdate, child: const Text('Update')),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return SafeArea(
      bottom: false,
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          margin: EdgeInsets.all(AppSpacing.lg),
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: colors.warning.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: colors.warning.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: colors.warning),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: AppFont.interSemiBold(fontSize: AppFontSize.sm, color: colors.textPrimary),
                ),
              ),
              IconButton(
                tooltip: 'Dismiss',
                onPressed: onDismiss,
                icon: Icon(Icons.close, size: 18, color: colors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
