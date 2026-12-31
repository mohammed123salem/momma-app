import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../models/delivery.dart';
import '../../services/app_exception.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import '../main_shell.dart' show LoadState;

// حقول منطقة وحدة.
class _ZoneRow {
  _ZoneRow([this.zone])
      : name = TextEditingController(text: zone?.name),
        nameAr = TextEditingController(text: zone?.nameAr),
        fee = TextEditingController(text: zone?.fee.toString());

  final DeliveryZone? zone; // null: منطقة جديدة
  final TextEditingController name;
  final TextEditingController nameAr;
  final TextEditingController fee;

  void dispose() {
    name.dispose();
    nameAr.dispose();
    fee.dispose();
  }
}

// مناطق التوصيل وأسعارها، والتوصيل المجاني.
class AdminDeliveryScreen extends StatefulWidget {
  const AdminDeliveryScreen({super.key});

  @override
  State<AdminDeliveryScreen> createState() => _AdminDeliveryScreenState();
}

class _AdminDeliveryScreenState extends State<AdminDeliveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _limit = TextEditingController(text: '100'); // اقتراح للبداية
  final List<_ZoneRow> _rows = [];
  bool _hasFree = true;
  LoadState _state = LoadState.loading;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _limit.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final settings = await StoreService.instance.readDelivery();
      if (!mounted) return;
      setState(() {
        _state = LoadState.ready;
        if (settings == null) {
          _rows.add(_ZoneRow()); // أول مرة: سطر فاضي جاهز للتعبئة
          return;
        }
        _rows.addAll(settings.zones.map(_ZoneRow.new));
        _hasFree = settings.freeOver != null;
        if (_hasFree) _limit.text = '${settings.freeOver}';
      });
    } on AppException {
      if (mounted) setState(() => _state = LoadState.failed);
    }
  }

  void _removeRow(_ZoneRow row) {
    setState(() => _rows.remove(row));
    // الحقول لسا مرسومة لحد نهاية هالإطار، فبنمسحها بعده.
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await StoreService.instance.saveDelivery(
        DeliverySettings(
          zones: [
            for (final row in _rows)
              DeliveryZone(
                id: row.zone?.id ?? StoreService.instance.newId(),
                name: row.name.text.trim(),
                nameAr: row.nameAr.text.trim(),
                fee: readNumber(row.fee.text)!,
              ),
          ],
          freeOver: _hasFree ? readNumber(_limit.text) : null,
        ),
      );
      if (!mounted) return;
      showMessage(context, context.tr('delivery_saved'));
      Navigator.pop(context);
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, context.tr(e.messageKey));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              PageHeader(title: context.tr('admin_delivery')),
              Expanded(child: _buildBody()),
              if (_state == LoadState.ready)
                BottomPanel(
                  children: [
                    AppButton(
                      label: context.tr('save'),
                      loading: _saving,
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

  Widget _buildBody() {
    switch (_state) {
      case LoadState.loading:
        return const Center(child: CircularProgressIndicator());
      case LoadState.failed:
        return EmptyState(
          icon: Icons.cloud_off_outlined,
          title: context.tr('load_failed'),
          message: context.tr('load_failed_text'),
          buttonLabel: context.tr('retry'),
          onPressed: () {
            setState(() => _state = LoadState.loading);
            _load();
          },
        );
      case LoadState.ready:
        return Form(
          key: _formKey,
          // مش ListView: الحقول اللي برا الشاشة لازم تنفحص كمان.
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [..._buildFree(), ..._buildZones()],
            ),
          ),
        );
    }
  }

  List<Widget> _buildFree() => [
        Text(context.tr('free_delivery'), style: context.text.h2),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final on in [true, false])
              ChoiceButton(
                label: context.tr(on ? 'free_on' : 'free_off'),
                selected: _hasFree == on,
                onPressed: () => setState(() => _hasFree = on),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (_hasFree)
          AppTextField(
            label: context.tr('free_from'),
            controller: _limit,
            numbersOnly: true,
            validator: (value) => checkPrice(context, value),
          ),
        const SizedBox(height: 10),
      ];

  List<Widget> _buildZones() => [
        Text(context.tr('zones'), style: context.text.h2),
        const SizedBox(height: 4),
        Text(
          context.tr(
            _rows.isEmpty ? 'zones_none' : 'zones_text',
            {'price': money(DeliverySettings.defaultFee)},
          ),
          style: context.text.small,
        ),
        const SizedBox(height: 16),
        for (final row in _rows) _buildRow(row),
        AppButton(
          label: context.tr('zone_add'),
          outlined: true,
          onPressed: () => setState(() => _rows.add(_ZoneRow())),
        ),
      ];

  Widget _buildRow(_ZoneRow row) {
    return Container(
      key: ObjectKey(row), // عشان كل حقل يضل مع منطقته بعد الحذف
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.line, width: 1.5),
      ),
      child: Column(
        children: [
          AppTextField(
            label: context.tr('name_ar'),
            controller: row.nameAr,
            validator: (value) => checkRequired(context, value),
          ),
          AppTextField(
            label: context.tr('name_en'),
            controller: row.name,
            validator: (value) => checkRequired(context, value),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  label: context.tr('price_label'),
                  controller: row.fee,
                  numbersOnly: true,
                  // 0 مسموح: ممكن منطقة توصيلها دايمًا مجاني.
                  validator: (value) => checkRequired(context, value),
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 29),
                child: SquareIconButton(
                  icon: Icons.delete_outline,
                  tooltip: context.tr('remove', {'name': row.nameAr.text}),
                  onPressed: () => _removeRow(row),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
