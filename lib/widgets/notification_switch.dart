import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../services/app_exception.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';

// مفتاح تشغيل الإشعارات، مع شرح إذا مش متاحة على هالجهاز.
class NotificationSwitch extends StatefulWidget {
  const NotificationSwitch({super.key});

  @override
  State<NotificationSwitch> createState() => _NotificationSwitchState();
}

class _NotificationSwitchState extends State<NotificationSwitch>
    with WidgetsBindingObserver {
  NotificationStatus? _status; // null: لسا بنفحص
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // ممكن المستخدم راح على إعدادات الجهاز وغيّر الإذن ورجع.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_busy) _check();
  }

  Future<void> _check() async {
    final status = await NotificationService.instance.status();
    if (mounted && !_busy) setState(() => _status = status);
  }

  Future<void> _change(bool on) async {
    setState(() => _busy = true);
    var status = _status;
    try {
      if (on) {
        status = await NotificationService.instance.turnOn();
      } else {
        await NotificationService.instance.turnOff();
        status = NotificationStatus.off;
      }
    } on AppException catch (e) {
      if (mounted) showMessage(context, context.tr(e.messageKey));
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final status = _status;
    final canChange =
        status == NotificationStatus.on || status == NotificationStatus.off;
    final textKey = switch (status) {
      NotificationStatus.blocked => 'notify_blocked',
      NotificationStatus.unsupported => 'notify_unsupported',
      _ => 'notify_text',
    };
    return MergeSemantics(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('notifications'), style: context.text.label),
                const SizedBox(height: 2),
                Text(context.tr(textKey), style: context.text.small),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (_busy)
            const SizedBox(
              width: 52,
              height: 40,
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            )
          else
            Switch(
              value: status == NotificationStatus.on,
              activeTrackColor: c.primary,
              activeThumbColor: Colors.white,
              onChanged: canChange ? _change : null,
            ),
        ],
      ),
    );
  }
}
