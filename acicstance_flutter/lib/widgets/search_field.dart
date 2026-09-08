import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
 
/// Shared search input — a tall, pill-shaped field with a blue-tinted
/// border/icon/hint so it reads clearly against the page instead of
/// blending into the background, and a trailing search icon (matching the
/// reference) plus a clear ("x") button that only appears once there's
/// text to clear. Used to filter browsable item lists (School Supplies,
/// Hygiene Kits) in place; it has no opinion on *how* filtering happens —
/// the caller reads [controller].text (usually via a listener) and filters
/// its own list.
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.controller, required this.hintText, this.onChanged});
 
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
 
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
 
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: colors.blueLight.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: colors.blueLight.withValues(alpha: 0.45), width: 1.4),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              cursorColor: colors.blueLight,
              style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textPrimary),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hintText,
                hintStyle: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.blueLight),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return GestureDetector(
                onTap: () {
                  controller.clear();
                  onChanged?.call('');
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Icon(Icons.close, size: 18, color: colors.textTertiary),
                ),
              );
            },
          ),
          Icon(Icons.search, size: 22, color: colors.blueLight),
        ],
      ),
    );
  }
}