import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';

/// What an Events / FAQs edit sheet pops with.
sealed class ContentFormResult<T> {
  const ContentFormResult();
}

class ContentSaved<T> extends ContentFormResult<T> {
  const ContentSaved(this.value);
  final T value;
}

class ContentDeleted<T> extends ContentFormResult<T> {
  const ContentDeleted();
}

/// One required text field in a content form.
class ContentField extends StatelessWidget {
  const ContentField({super.key, required this.controller, required this.label, required this.showError, this.lines = 1});

  final TextEditingController controller;
  final String label;
  final bool showError;
  final int lines;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => TextField(
      controller: controller,
      minLines: lines,
      maxLines: lines == 1 ? 1 : lines + 4,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: lines > 1,
        border: const OutlineInputBorder(),
        errorText: showError && controller.text.trim().isEmpty ? 'Required' : null,
      ),
    ),
  );
}

/// Shared body of the Events / FAQs edit sheets: fields, a "Show to
/// students" switch, Save, and Delete for existing rows.
class ContentForm extends StatelessWidget {
  const ContentForm({
    super.key,
    required this.fields,
    required this.published,
    required this.onPublishedChanged,
    required this.onSave,
    this.onDelete,
  });

  final List<Widget> fields;
  final bool published;
  final ValueChanged<bool> onPublishedChanged;
  final VoidCallback onSave;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final f in fields) ...[f, SizedBox(height: AppSpacing.md)],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: published,
          onChanged: onPublishedChanged,
          title: Text('Show to students', style: AppFont.interSemiBold(fontSize: AppFontSize.md, color: colors.textPrimary)),
          subtitle: Text(
            published ? 'Visible in the app now' : 'Hidden — kept here for later',
            style: AppFont.interRegular(fontSize: AppFontSize.sm, color: colors.textTertiary),
          ),
        ),
        SizedBox(height: AppSpacing.md),
        AppButton(label: 'Save', onPressed: onSave),
        if (onDelete case final delete?) ...[
          SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            onPressed: delete,
            icon: Icon(Icons.delete_outline, color: colors.error),
            label: Text('Delete', style: AppFont.interSemiBold(fontSize: AppFontSize.md, color: colors.error)),
          ),
        ],
      ],
    );
  }
}
