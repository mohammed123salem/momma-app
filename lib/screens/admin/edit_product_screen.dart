import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../data/mock_products.dart';
import '../../l10n/strings.dart';
import '../../models/models.dart';
import '../../services/app_exception.dart';
import '../../services/photo_service.dart';
import '../../services/store_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';

// سطر واحد: مقاس وكميته.
class _SizeRow {
  _SizeRow([String size = '', int? stock])
      : size = TextEditingController(text: size),
        stock = TextEditingController(text: stock?.toString() ?? '');

  final TextEditingController size;
  final TextEditingController stock;

  void dispose() {
    size.dispose();
    stock.dispose();
  }
}

// إضافة منتج جديد، أو تعديل منتج موجود إذا product مش null.
class EditProductScreen extends StatefulWidget {
  const EditProductScreen({super.key, this.product});

  final Product? product;

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _nameAr = TextEditingController();
  final _text = TextEditingController();
  final _textAr = TextEditingController();
  final _price = TextEditingController();
  final _oneStock = TextEditingController(); // الكمية إذا المنتج مقاس واحد
  final List<_SizeRow> _rows = [];

  String _category = categories[1]; // أول وحدة "الكل"، مش قسم حقيقي
  bool _hasSizes = true;
  Uint8List? _photo; // صورة جديدة لسا ما انحفظت
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    if (product == null) {
      _rows.addAll([for (final s in const ['S', 'M', 'L', 'XL']) _SizeRow(s)]);
      return;
    }
    _name.text = product.name;
    _nameAr.text = product.nameAr;
    _text.text = product.description;
    _textAr.text = product.descriptionAr;
    _price.text = '${product.price}';
    if (categories.contains(product.category)) _category = product.category;
    _hasSizes = !product.sizes.contains(oneSize);
    if (_hasSizes) {
      _rows.addAll(
        [for (final s in product.sizes) _SizeRow(s, product.stock[s])],
      );
    } else {
      _oneStock.text = product.stock[oneSize]?.toString() ?? '';
      _rows.add(_SizeRow());
    }
  }

  @override
  void dispose() {
    for (final field in [_name, _nameAr, _text, _textAr, _price, _oneStock]) {
      field.dispose();
    }
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final photo = await PhotoService.instance.pick();
      if (photo != null && mounted) setState(() => _photo = photo);
    } on AppException catch (e) {
      if (mounted) showMessage(context, context.tr(e.messageKey));
    }
  }

  void _removeRow(_SizeRow row) {
    setState(() => _rows.remove(row));
    // الحقول لسا مرسومة لحد نهاية هالإطار، فبنمسحها بعده.
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  // بتجمع المقاسات والكميات من الحقول.
  Map<String, int?> _readSizes() {
    if (!_hasSizes) return {oneSize: readNumber(_oneStock.text)};
    return {
      for (final row in _rows) row.size.text.trim(): readNumber(row.stock.text),
    };
  }

  Future<void> _save() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;
    if (_photo == null && widget.product == null) {
      showMessage(context, context.tr('photo_needed'));
      return;
    }
    final seen = <String>{};
    for (final row in _hasSizes ? _rows : const <_SizeRow>[]) {
      final size = row.size.text.trim();
      if (!seen.add(size)) {
        showMessage(context, context.tr('size_twice', {'size': size}));
        return;
      }
    }

    final sizes = _readSizes();
    final product = Product(
      id: widget.product?.id ?? '',
      name: _name.text.trim(),
      nameAr: _nameAr.text.trim(),
      category: _category,
      price: readNumber(_price.text)!,
      description: _text.text.trim(),
      descriptionAr: _textAr.text.trim(),
      sizes: sizes.keys.toList(),
      imageUrl: widget.product?.imageUrl ?? '',
      stock: {
        for (final entry in sizes.entries)
          if (entry.value case final count?) entry.key: count,
      },
    );
    FocusScope.of(context).unfocus();
    await _run(
      () => StoreService.instance.saveProduct(
        product,
        before: widget.product,
        photo: _photo,
      ),
      'product_saved',
    );
  }

  Future<void> _delete() async {
    final product = widget.product!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDialog(
        title: context.tr('product_delete_title'),
        message: context.tr(
          'product_delete_text',
          {'name': context.productName(product)},
        ),
        confirmLabel: context.tr('product_delete'),
        cancelLabel: context.tr('keep'),
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(
      () => StoreService.instance.deleteProduct(product),
      'product_deleted',
    );
  }

  // الحفظ والحذف نفس الخطوات: تحميل، وبعدها رسالة ورجوع، أو رسالة خطأ.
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
    final product = widget.product;
    return PopScope(
      canPop: !_loading, // ما بنطلع بنص الحفظ
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              PageHeader(
                title:
                    context.tr(product == null ? 'product_add' : 'product_edit'),
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  // مش ListView: الحقول اللي برا الشاشة لازم تنفحص كمان.
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPhoto(),
                        const SizedBox(height: 22),
                        ..._buildFields(),
                        ..._buildSizes(),
                        if (product != null)
                          AppButton(
                            label: context.tr('product_delete'),
                            outlined: true,
                            onPressed: _loading ? null : _delete,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              BottomPanel(
                children: [
                  AppButton(
                    label: context
                        .tr(product == null ? 'product_add' : 'save'),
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

  Widget _buildPhoto() {
    final photo = _photo;
    final product = widget.product;
    const width = 120.0;
    const height = 144.0;
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: photo != null
              ? Image.memory(
                  photo,
                  width: width,
                  height: height,
                  fit: BoxFit.cover,
                )
              : product != null
                  ? ProductImage(product: product, width: width, height: height)
                  : Container(
                      width: width,
                      height: height,
                      color: context.colors.soft,
                      child: Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 32,
                        color: context.colors.muted,
                      ),
                    ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: AppButton(
            label: context.tr(
              photo == null && product == null ? 'photo_add' : 'photo_change',
            ),
            outlined: true,
            onPressed: _loading ? null : _pickPhoto,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildFields() {
    return [
      AppTextField(
        label: context.tr('name_ar'),
        controller: _nameAr,
        validator: (value) => checkRequired(context, value),
      ),
      AppTextField(
        label: context.tr('name_en'),
        controller: _name,
        validator: (value) => checkRequired(context, value),
      ),
      AppTextField(
        label: context.tr('price_label'),
        controller: _price,
        numbersOnly: true,
        validator: (value) => checkPrice(context, value),
      ),
      Text(context.tr('category'), style: context.text.label),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final category in categories.skip(1))
            ChoiceButton(
              label: context.tr('cat_$category'),
              selected: category == _category,
              onPressed: () => setState(() => _category = category),
            ),
        ],
      ),
      const SizedBox(height: 18),
      AppTextField(
        label: context.tr('text_ar'),
        controller: _textAr,
        maxLines: 3,
        validator: (value) => checkRequired(context, value),
      ),
      AppTextField(
        label: context.tr('text_en'),
        controller: _text,
        maxLines: 3,
        validator: (value) => checkRequired(context, value),
      ),
    ];
  }

  List<Widget> _buildSizes() {
    return [
      Text(context.tr('sizes'), style: context.text.h2),
      const SizedBox(height: 4),
      Text(context.tr('sizes_text'), style: context.text.small),
      const SizedBox(height: 14),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ChoiceButton(
            label: context.tr('has_sizes'),
            selected: _hasSizes,
            onPressed: () => setState(() => _hasSizes = true),
          ),
          ChoiceButton(
            label: context.sizeName(oneSize),
            selected: !_hasSizes,
            onPressed: () => setState(() => _hasSizes = false),
          ),
        ],
      ),
      const SizedBox(height: 18),
      if (!_hasSizes)
        _stockField(_oneStock)
      else ...[
        for (final row in _rows)
          Row(
            key: ObjectKey(row), // عشان كل حقل يضل مع سطره بعد الحذف
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  label: context.tr('size'),
                  controller: row.size,
                  validator: (value) => checkSize(context, value),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: _stockField(row.stock)),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 29),
                child: SquareIconButton(
                  icon: Icons.delete_outline,
                  tooltip: context.tr('remove', {'name': row.size.text}),
                  // لازم يضل مقاس واحد على الأقل.
                  onPressed: _rows.length > 1 ? () => _removeRow(row) : null,
                ),
              ),
            ],
          ),
        AppButton(
          label: context.tr('size_add'),
          outlined: true,
          onPressed: () => setState(() => _rows.add(_SizeRow())),
        ),
        const SizedBox(height: 12),
      ],
    ];
  }

  Widget _stockField(TextEditingController controller) => AppTextField(
        label: context.tr('quantity'),
        hint: context.tr('no_limit'),
        controller: controller,
        numbersOnly: true,
      );
}
