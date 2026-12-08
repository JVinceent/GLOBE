import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/officer_repository.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/load_builder.dart';
import '../../widgets/search_field.dart';
import 'console_page.dart';

/// Members & roles (B5, admins only): find someone by name or SR Code and
/// make them an officer (or back to student). The server enforces it —
/// `set_user_role` is admin-only and an admin can't demote themselves.
/// This is how next year's officers get access (D12 handover).
class OfficerMembersScreen extends StatefulWidget {
  const OfficerMembersScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<OfficerMembersScreen> createState() => _OfficerMembersScreenState();
}

class _OfficerMembersScreenState extends State<OfficerMembersScreen> {
  final _search = TextEditingController();
  String _query = '';
  int _version = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static String _roleLabel(UserRole r) => switch (r) {
    UserRole.student => 'Student',
    UserRole.officer => 'Officer',
    UserRole.admin => 'Admin',
  };

  Future<void> _setRole(Member m, UserRole role) async {
    if (role == m.role) return;
    final repo = context.read<OfficerRepository>();
    final ok = await runConsoleAction(
      context,
      () => repo.setRole(m.id, role),
      title: 'Change member role?',
      actionLabel: 'Change role',
      description: 'Set ${m.name}’s role to ${_roleLabel(role)}.',
      successTitle: 'Member role updated',
      successDescription: '${m.name} is now ${_roleLabel(role).toLowerCase()}.',
    );
    if (ok && mounted) setState(() => _version++);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return ConsolePage(
      title: 'Members & roles',
      onBack: widget.onBack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(bottom: AppSpacing.lg),
            child: SearchField(
              controller: _search,
              hintText: 'Search name or SR Code',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          LoadBuilder<List<Member>>(
            key: ValueKey('$_query/$_version'),
            load: () => context.read<OfficerRepository>().members(_query),
            builder: (context, members) => members.isEmpty
                ? Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                    child: const EmptyState(title: 'No one found', subtitle: 'Try a different name or SR Code.'),
                  )
                : AppCard(
                    margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (i, m) in members.indexed)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: i < members.length - 1
                                ? BoxDecoration(border: Border(bottom: BorderSide(color: colors.border)))
                                : null,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(m.name, style: AppFont.interBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
                                      if (m.srCode case final sr?)
                                        Text(sr, style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary)),
                                    ],
                                  ),
                                ),
                                DropdownButton<UserRole>(
                                  value: m.role,
                                  underline: const SizedBox.shrink(),
                                  items: [
                                    for (final r in UserRole.values) DropdownMenuItem(value: r, child: Text(_roleLabel(r))),
                                  ],
                                  onChanged: (r) => r == null ? null : _setRole(m, r),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
