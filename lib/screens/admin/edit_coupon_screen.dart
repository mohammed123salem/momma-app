import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/coupon.dart';
import '../../services/app_exception.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';

// إضافة كوبون جديد، أو تعديل كوبون موجود إذا coupon مش null.
class EditCouponScreen extends StatefulWidget {
  const EditCouponScreen({super.key, this.coupon});

  final Coupon? coupon;

  @override
  State<EditCouponScreen> createState() => _EditCouponScreenState();
}

class _EditCouponScreenState extends State<EditCouponScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.coupon?.code);
  late final _value =
      TextEditingController(text: widget.coupon?.value.toString());
  late final _min = TextEditingController(text: _minText());
  late final _max =
      TextEditingController(text: widget.coupon?.maxUses?.toString());

  late bool _isPercent = widget.coupon?.isPercent ?? true;
  late bool _active = widget.coupon?.active ?? true;
  late DateTime? _expires = widget.coupon?.expires;
  bool _loading = false;

  bool get _isNew => widget.coupon == null;

  // 0 يعني بدون حد، فبنخلي الحقل فاضي.
  String? _minText() {
    final value = widget.coupon?.minSubtotal ?? 0;
    return value == 0 ? null : '$value';
  }

  @override
  void dispose() {
    for (final field in [_code, _value, _min, _max]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final current = _expires;
    final day = await showDatePicker(
      context: context,
      // initialDate لازم يكون بعد firstDate، والكوبون ممكن يكون منتهي.
      initialDate: current != null && current.isAfter(now) ? current : now,
      firstDate: now,
      lastDate: DateTime(now.year + 3),
    );
    if (day == null || !mounted) return;
    // بيضل شغال لآخر هاليوم.
    setState(() => _expires = DateTime(day.year, day.month, day.day, 23, 59));
  }

  Future<void> _save() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final coupon = Coupon(
      code: Coupon.cleanCode(_code.text),
      isPercent: _isPercent,
      value: readNumber(_value.text)!,
      minSubtotal: readNumber(_min.text) ?? 0,
      maxUses: readNumber(_max.text),
      expires: _expires,
      active: _active,
    );
    await _run(
      () => StoreService.instance.saveCoupon(coupon, isNew: _isNew),
      'coupon_saved',
    );
  }

  Future<void> _delete() async {
    final coupon = widget.coupon!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDialog(
        title: context.tr('coupon_delete_title'),
        message: context.tr('coupon_delete_text', {'code': coupon.code}),
        confirmLabel: context.tr('coupon_delete'),
        cancelLabel: context.tr('keep'),
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(
      () => StoreService.instance.deleteCoupon(coupon),
      'coupon_deleted',
    );
  }

  Future<void> _run(Future<void> Function() action, String doneKey) async {
    setState(() => _loading = true);
    try {
      await action();
      if (!mounted) return;
      showMessage(context, context.tr(doneKey));
      Navigator.pop(context);
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMessage(context, context.tr(e.messageKey));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_loading,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              PageHeader(
                title: context.tr(_isNew ? 'coupon_add' : 'coupon_edit'),
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _buildFields(),
                    ),
                  ),
                ),
              ),
              BottomPanel(
                children: [
                  AppButton(
                    label: context.tr(_isNew ? 'coupon_add' : 'save'),
                    loading: _loading,
                    onPressed: _save,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFields() {
    final expires = _expires;
    return [
      // الكود هو اسم المستند، فما بيتغير بعد الإنشاء.
      if (_isNew)
        AppTextField(
          label: context.tr('coupon_code'),
          hint: 'MOMMA10',
          controller: _code,
          validator: (value) =>
              Coupon.codePattern.hasMatch(Coupon.cleanCode(value ?? ''))
                  ? null
                  : context.tr('err_code'),
        )
      else ...[
        Text(widget.coupon!.code, style: context.text.h1),
        const SizedBox(height: 18),
      ],
      _buildChoice(
        'coupon_type',
        {true: 'coupon_percent', false: 'coupon_amount'},
        _isPercent,
        (value) => _isPercent = value,
      ),
      AppTextField(
        label: context.tr(_isPercent ? 'percent_label' : 'amount_label'),
        controller: _value,
        numbersOnly: true,
        validator: (value) {
          final number = readNumber(value ?? '') ?? 0;
          if (_isPercent) {
            return number >= 1 && number <= 100
                ? null
                : context.tr('err_percent');
          }
          return checkPrice(context, value);
        },
      ),
      AppTextField(
        label: context.tr('coupon_min'),
        hint: context.tr('no_limit'),
        controller: _min,
        numbersOnly: true,
      ),
      AppTextField(
        label: context.tr('coupon_max'),
        hint: context.tr('no_limit'),
        controller: _max,
        numbersOnly: true,
      ),
      Text(context.tr('coupon_expires'), style: context.text.label),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ChoiceButton(
            label: context.tr('coupon_forever'),
            selected: expires == null,
            onPressed: () => setState(() => _expires = null),
          ),
          ChoiceButton(
            label: expires == null
                ? context.tr('coupon_pick_date')
                : context.date(expires),
            selected: expires != null,
            onPressed: _pickDate,
          ),
        ],
      ),
      const SizedBox(height: 18),
      _buildChoice(
        'coupon_status',
        {true: 'free_on', false: 'free_off'},
        _active,
        (value) => _active = value,
      ),
      if (!_isNew)
        AppButton(
          label: context.tr('coupon_delete'),
          outlined: true,
          onPressed: _loading ? null : _delete,
        ),
    ];
  }

  Widget _buildChoice(
    String labelKey,
    Map<bool, String> options,
    bool selected,
    void Function(bool) onChanged,
  ) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr(labelKey), style: context.text.label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final MapEntry(:key, :value) in options.entries)
                  ChoiceButton(
                    label: context.tr(value),
                    selected: key == selected,
                    onPressed: () => setState(() => onChanged(key)),
                  ),
              ],
            ),
          ],
        ),
      );
}
