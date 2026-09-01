import 'package:flutter/material.dart';
import '../models/status.dart';
import '../theme/app_theme.dart';

/// Ports `.inv-status` — the shared dot+label availability pill reused by
/// Inventory category rows, item cards (Phase 10), and (as `.tx-status`, a
/// borderless variant already ported separately in Phase 5's
/// `transaction_history.dart`) Transaction History rows, via acicstance-app's
/// `app/components/StatusPill.tsx`.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.data});

  final StatusPillData data;

  @override
  Widget build(BuildContext context) {
    final pair = _colorsFor(data.type);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 9),
      decoration: BoxDecoration(color: pair.bg, borderRadius: BorderRadius.circular(AppRadii.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: pair.fg, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(
            data.label.toUpperCase(),
            style: AppFont.interBold(fontSize: AppFontSize.sm, color: pair.fg).copyWith(letterSpacing: AppLetterSpacing.tight),
          ),
        ],
      ),
    );
  }

  StatusColorPair _colorsFor(StatusType type) {
    switch (type) {
      case StatusType.positive:
        return StatusColors.positive;
      case StatusType.attention:
        return StatusColors.attention;
      case StatusType.unavailable:
        return StatusColors.unavailable;
      case StatusType.informational:
        return StatusColors.informational;
    }
  }
}
