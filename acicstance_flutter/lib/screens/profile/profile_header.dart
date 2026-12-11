import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'photo_crop_screen.dart';
import 'profile_photo.dart';

class ProfileHeader extends StatefulWidget {
  const ProfileHeader({
    super.key,
    required this.name,
    required this.isGuest,
    this.srCode,
    this.section,
    this.avatarUrl,
    this.photoKey,
  });

  final String name;
  final bool isGuest;
  final String? srCode;
  final String? section;

  /// Google profile picture, shown when the user hasn't picked their own.
  final String? avatarUrl;

  /// Identifies the signed-in user for the device-local photo. Null disables
  /// picking (guests).
  final String? photoKey;

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader> {
  Uint8List? _photo;

  String get name => widget.name;
  bool get isGuest => widget.isGuest;
  String? get srCode => widget.srCode;
  String? get section => widget.section;

  bool get _canEdit => !isGuest && widget.photoKey != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ProfileHeader old) {
    super.didUpdateWidget(old);
    if (old.photoKey != widget.photoKey) _load();
  }

  Future<void> _load() async {
    final key = widget.photoKey;
    if (key == null) return;
    final bytes = await ProfilePhoto.load(key);
    if (mounted) setState(() => _photo = bytes);
  }

  Future<void> _pick() async {
    final picked = await ProfilePhoto.pick();
    if (picked == null || !mounted) return;
    final cropped = await Navigator.of(context, rootNavigator: true).push<Uint8List>(
      MaterialPageRoute(fullscreenDialog: true, builder: (_) => PhotoCropScreen(image: picked)),
    );
    if (cropped == null || !mounted) return;
    await ProfilePhoto.save(widget.photoKey!, cropped);
    if (mounted) setState(() => _photo = cropped);
  }

  Future<void> _remove() async {
    await ProfilePhoto.remove(widget.photoKey!);
    if (mounted) setState(() => _photo = null);
  }

  Future<void> _edit() async {
    const buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadii.sm)));
    final labelStyle = AppFont.poppinsSemiBold(fontSize: 14);
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
        constraints: const BoxConstraints(maxWidth: 400),
        insetPadding: const EdgeInsets.all(24),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Profile photo',
                textAlign: TextAlign.center,
                style: AppFont.poppinsBold(fontSize: 20, color: Brand.onboardingNavy),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Pick a photo from your gallery to show on your profile.',
                textAlign: TextAlign.center,
                style: AppFont.poppinsRegular(fontSize: 14, color: lightColors.textSecondary).copyWith(height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Brand.blueDeep,
                        side: const BorderSide(color: Brand.blueDeep),
                        shape: buttonShape,
                        textStyle: labelStyle,
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Brand.blueDeep,
                        foregroundColor: Colors.white,
                        shape: buttonShape,
                        textStyle: labelStyle,
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                      ),
                      onPressed: () => Navigator.pop(context, 'pick'),
                      child: const Text('Choose photo'),
                    ),
                  ),
                ],
              ),
              if (_photo != null) ...[
                const SizedBox(height: AppSpacing.xs),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Brand.blueDeep,
                    textStyle: labelStyle,
                    minimumSize: const Size(0, 44),
                  ),
                  onPressed: () => Navigator.pop(context, 'remove'),
                  child: Text(widget.avatarUrl != null ? 'Use Google photo' : 'Remove photo'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (choice == 'pick') await _pick();
    if (choice == 'remove') await _remove();
  }

  Widget _initial() => Text(
        name.characters.first.toUpperCase(),
        style: AppFont.poppinsExtraBold(fontSize: AppFontSize.displayLg, color: Colors.white),
      );

  Widget _avatarContent() {
    if (isGuest) return _initial();
    if (_photo != null) {
      return Image.memory(_photo!, width: 100, height: 100, fit: BoxFit.cover);
    }
    final url = widget.avatarUrl;
    if (url != null) {
      return Image.network(
        url,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _initial(),
        loadingBuilder: (_, child, progress) => progress == null ? child : _initial(),
      );
    }
    return _initial();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    final detailStyle = AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textSecondary);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.blueLight.withValues(alpha: 0.07),
            colors.blueLight.withValues(alpha: 0.05),
            colors.blueLight.withValues(alpha: 0),
          ],
          stops: const [0, 0.5, 1],
        ),
      ),
      child: CustomPaint(
        painter: _ProfileWaves(colors.blueLight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.xl),
          child: Column(
            children: [
              Semantics(
                button: _canEdit,
                label: _canEdit ? 'Change profile photo' : null,
                child: GestureDetector(
                  onTap: _canEdit ? _edit : null,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        alignment: Alignment.center,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Brand.blueDeep,
                          border: Border.all(color: colors.surface, width: 4),
                          boxShadow: [
                            BoxShadow(color: colors.blueLight.withValues(alpha: 0.16), blurRadius: 16, offset: const Offset(0, 3)),
                          ],
                        ),
                        child: _avatarContent(),
                      ),
                      if (_canEdit)
                        Positioned(
                          right: -2,
                          bottom: 2,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.blueLight,
                              border: Border.all(color: colors.surface, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt_outlined, size: 15, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                isGuest ? 'Hello, Guest' : name,
                textAlign: TextAlign.center,
                style: AppFont.poppinsExtraBold(fontSize: AppFontSize.xxl, color: colors.textPrimary).copyWith(height: 1.2),
              ),
              if (isGuest || srCode != null || section != null) const SizedBox(height: AppSpacing.xs),
              if (isGuest)
                Text('Log in to save your points and history', textAlign: TextAlign.center, style: detailStyle)
              else if (srCode != null || section != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (srCode != null)
                      Flexible(child: Text('SR Code: $srCode', textAlign: TextAlign.center, style: detailStyle)),
                    if (srCode != null && section != null)
                      Container(
                        height: 14,
                        width: 1,
                        color: colors.border,
                        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      ),
                    if (section != null)
                      Flexible(child: Text('Section: $section', textAlign: TextAlign.center, style: detailStyle)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileWaves extends CustomPainter {
  const _ProfileWaves(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0.06), color.withValues(alpha: 0)],
        stops: const [0, 0.52, 0.88],
      ).createShader(Offset.zero & size);

    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..cubicTo(width * 0.24, height * 0.14, width * 0.38, height * 0.42, width * 0.59, height * 0.48)
        ..quadraticBezierTo(width * 0.82, height * 0.55, width, height * 0.76)
        ..lineTo(width, height)
        ..lineTo(0, height)
        ..close(),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(width, height * 0.05)
        ..cubicTo(width * 0.78, height * 0.18, width * 0.63, height * 0.41, width * 0.4, height * 0.46)
        ..quadraticBezierTo(width * 0.18, height * 0.52, 0, height * 0.78)
        ..lineTo(0, height)
        ..lineTo(width, height)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProfileWaves oldDelegate) => oldDelegate.color != color;
}
