import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/officer_repository.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/load_builder.dart';
import '../../widgets/profile_row.dart';
import 'console_page.dart';
import 'content_form.dart';

/// FAQs (B5 part 2): add, edit, hide or delete what the FAQs screen shows.
class OfficerFaqsScreen extends StatefulWidget {
  const OfficerFaqsScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<OfficerFaqsScreen> createState() => _OfficerFaqsScreenState();
}

class _OfficerFaqsScreenState extends State<OfficerFaqsScreen> {
  int _version = 0;

  Future<void> _open([FaqDraft? faq]) async {
    final repo = context.read<OfficerRepository>();
    final result = await showConsoleSheet<ContentFormResult<FaqDraft>>(
      context,
      title: faq == null ? 'New question' : 'Edit question',
      builder: (_) => _FaqForm(faq: faq),
    );
    if (result == null || !mounted) return;
    final ok = switch (result) {
      ContentSaved(:final value) => await runConsoleAction(
        context,
        () => repo.saveFaq(value),
        title: 'Save this question?',
        actionLabel: 'Save question',
        description: value.isPublished ? 'Make this question visible in the FAQs.' : 'Save this question as hidden.',
        successTitle: 'Question saved',
        successDescription: value.isPublished ? 'Students can see it in the FAQs.' : 'This question is hidden from students.',
      ),
      ContentDeleted() => await _delete(repo, faq!),
    };
    if (ok && mounted) setState(() => _version++);
  }

  Future<bool> _delete(OfficerRepository repo, FaqDraft faq) => runConsoleAction(
    context,
    () => repo.deleteFaq(faq.id!),
    title: 'Delete this question?',
    actionLabel: 'Delete question',
    description: '“${faq.question}” will be removed from the FAQs.',
    successTitle: 'Question deleted',
    successDescription: 'The question was removed from the FAQs.',
  );

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context).colors;
    return ConsolePage(
      title: 'FAQs',
      onBack: widget.onBack,
      action: TextButton.icon(onPressed: _open, icon: const Icon(Icons.add), label: const Text('Add')),
      child: LoadBuilder<List<FaqDraft>>(
        key: ValueKey(_version),
        load: context.read<OfficerRepository>().consoleFaqs,
        builder: (context, faqs) => faqs.isEmpty
            ? Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: const EmptyState(title: 'No questions yet', subtitle: 'Add one — it shows on the FAQs screen.'),
              )
            : AppCard(
                margin: EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (i, f) in faqs.indexed)
                      ProfileRow(
                        icon: Icon(
                          f.isPublished ? Icons.help_outline : Icons.visibility_off_outlined,
                          size: 20,
                          color: f.isPublished ? colors.blueLight : colors.textTertiary,
                        ),
                        title: f.question,
                        subtitle: f.isPublished ? f.answer : 'Hidden · ${f.answer}',
                        onPressed: () => _open(f),
                        isLast: i == faqs.length - 1,
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _FaqForm extends StatefulWidget {
  const _FaqForm({this.faq});

  final FaqDraft? faq;

  @override
  State<_FaqForm> createState() => _FaqFormState();
}

class _FaqFormState extends State<_FaqForm> {
  late final _question = TextEditingController(text: widget.faq?.question);
  late final _answer = TextEditingController(text: widget.faq?.answer);
  late bool _published = widget.faq?.isPublished ?? true;
  bool _showErrors = false;

  @override
  void dispose() {
    _question.dispose();
    _answer.dispose();
    super.dispose();
  }

  void _save() {
    if (_question.text.trim().isEmpty || _answer.text.trim().isEmpty) {
      setState(() => _showErrors = true);
      return;
    }
    Navigator.of(context).pop(
      ContentSaved(
        FaqDraft(
          id: widget.faq?.id,
          question: _question.text.trim(),
          answer: _answer.text.trim(),
          isPublished: _published,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ContentForm(
    fields: [
      ContentField(controller: _question, label: 'Question', showError: _showErrors, lines: 2),
      ContentField(controller: _answer, label: 'Answer', showError: _showErrors, lines: 4),
    ],
    published: _published,
    onPublishedChanged: (v) => setState(() => _published = v),
    onSave: _save,
    onDelete: widget.faq == null ? null : () => Navigator.of(context).pop(const ContentDeleted<FaqDraft>()),
  );
}
