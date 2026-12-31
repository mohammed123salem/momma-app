import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/strings.dart';
import '../../models/error_report.dart';
import '../../services/app_exception.dart';
import '../../services/error_reporter.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';

// الأخطاء اللي صارت عند الزبائن أو بالسيرفر، الأحدث أول.
class AdminErrorsScreen extends StatefulWidget {
  const AdminErrorsScreen({super.key});

  @override
  State<AdminErrorsScreen> createState() => _AdminErrorsScreenState();
}

class _AdminErrorsScreenState extends State<AdminErrorsScreen> {
  late Stream<List<ErrorReport>> _errors = StoreService.instance.watchErrors();
  bool _loading = false;

  Future<void> _sendTest() async {
    setState(() => _loading = true);
    await _run(ErrorReporter.instance.sendTest, 'error_test_sent');
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _copy(ErrorReport error) async {
    await Clipboard.setData(ClipboardData(text: error.details));
    if (mounted) showMessage(context, context.tr('error_copied'));
  }

  Future<void> _run(Future<void> Function() action, String doneKey) async {
    try {
      await action();
      if (mounted) showMessage(context, context.tr(doneKey));
    } on AppException catch (e) {
      if (mounted) showMessage(context, context.tr(e.messageKey));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: context.tr('admin_errors')),
            Expanded(
              child: StreamBuilder<List<ErrorReport>>(
                stream: _errors,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return EmptyState(
                      icon: Icons.cloud_off_outlined,
                      title: context.tr('load_failed'),
                      message: context.tr('load_failed_text'),
                      buttonLabel: context.tr('retry'),
                      onPressed: () => setState(
                        () => _errors = StoreService.instance.watchErrors(),
                      ),
                    );
                  }
                  final errors = snapshot.data;
                  if (errors == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (errors.isEmpty) {
                    return EmptyState(
                      icon: Icons.verified_outlined,
                      title: context.tr('errors_empty'),
                      message: context.tr('errors_empty_text'),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: errors.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) => _buildError(errors[index]),
                  );
                },
              ),
            ),
            BottomPanel(
              children: [
                AppButton(
                  label: context.tr('error_test'),
                  outlined: true,
                  loading: _loading,
                  onPressed: _sendTest,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(ErrorReport error) {
    final time = TimeOfDay.fromDateTime(error.lastSeen).format(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.line, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // نص الخطأ دايمًا إنجليزي.
          Text(
            error.message,
            style: context.text.item,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 8),
          Text(
            error.source,
            style: context.text.small,
            textDirection: TextDirection.ltr,
          ),
          Text(
            context.tr('error_count', {'n': error.count}),
            style: context.text.small,
          ),
          Text(
            context.tr(
              'error_last',
              {'date': '${context.date(error.lastSeen)} · $time'},
            ),
            style: context.text.small,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceButton(
                label: context.tr('error_copy'),
                selected: false,
                onPressed: () => _copy(error),
              ),
              ChoiceButton(
                label: context.tr('error_fixed'),
                selected: false,
                onPressed: () => _run(
                  () => StoreService.instance.deleteError(error),
                  'error_removed',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
