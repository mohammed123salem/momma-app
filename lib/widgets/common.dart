import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../services/photo_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';

// الويدجتس الصغيرة المشتركة بين الشاشات.

// ---------- الزر ----------
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.loading = false,
    this.background,
    this.foreground = Colors.white,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final bool loading;
  final Color? background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = outlined ? c.accent : foreground;
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: TextButton(
        onPressed: loading ? null : onPressed,
        style: TextButton.styleFrom(
          backgroundColor: outlined ? Colors.transparent : background ?? c.primary,
          // اللون بيضل نفسه وقت التحميل بدل ما يصير رمادي.
          disabledBackgroundColor: outlined
              ? Colors.transparent
              : loading
                  ? background ?? c.primary
                  : c.soft,
          foregroundColor: color,
          disabledForegroundColor: c.muted,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: outlined
                ? BorderSide(color: c.accent, width: 1.5)
                : BorderSide.none,
          ),
          textStyle: buttonTextStyle,
        ),
        child: loading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: color),
              )
            : Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

// ---------- زر أيقونة مربع ----------
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.background,
  });

  final IconData icon;
  final String tooltip; // بيقرأه قارئ الشاشة كمان
  final VoidCallback? onPressed;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: 44,
      height: 44,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, size: 22),
        style: IconButton.styleFrom(
          foregroundColor: color ?? c.ink,
          backgroundColor: background ?? c.soft,
          disabledBackgroundColor: background ?? c.soft,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.background});

  final Color? background;

  @override
  Widget build(BuildContext context) {
    return SquareIconButton(
      icon: Icons.arrow_back, // بتنقلب لليمين لحالها بالعربي
      tooltip: context.tr('back'),
      background: background,
      onPressed: () => Navigator.pop(context),
    );
  }
}

// ---------- حقل إدخال مع عنوان ----------
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint = '',
    this.validator,
    this.isPassword = false,
    this.keyboardType,
    this.maxLines = 1,
    this.numbersOnly = false,
    this.autofill,
    this.isLast = false,
    this.onSubmit,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final String? Function(String?)? validator;
  final bool isPassword;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool numbersOnly;
  final String? autofill; // بيخلي الجهاز يقترح الإيميل وكلمة السر المحفوظة
  final bool isLast; // آخر حقل: زر الكيبورد بيصير "تم" بدل "التالي"
  final VoidCallback? onSubmit;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hidden = widget.isPassword;

  @override
  Widget build(BuildContext context) {
    final multiline = widget.maxLines > 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label, style: context.text.label),
          const SizedBox(height: 6),
          TextFormField(
            controller: widget.controller,
            validator: widget.validator,
            obscureText: _hidden,
            keyboardType: multiline
                ? TextInputType.multiline
                : widget.numbersOnly
                    ? TextInputType.number
                    : widget.keyboardType,
            // الكيبورد العربي ممكن يكتب ٠١٢، فبنقبلهم كمان.
            inputFormatters: widget.numbersOnly
                ? [
                    FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩]')),
                    LengthLimitingTextInputFormatter(5),
                  ]
                : null,
            maxLines: widget.maxLines,
            autofillHints: widget.autofill == null ? null : [widget.autofill!],
            textInputAction: multiline
                ? TextInputAction.newline
                : widget.isLast
                    ? TextInputAction.done
                    : TextInputAction.next,
            onFieldSubmitted: (_) => widget.onSubmit?.call(),
            style: TextStyle(fontSize: 16, color: context.colors.ink),
            decoration: InputDecoration(
              hintText: widget.hint,
              suffixIcon: !widget.isPassword
                  ? null
                  : IconButton(
                      tooltip: context
                          .tr(_hidden ? 'show_password' : 'hide_password'),
                      icon: Icon(
                        _hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: context.colors.muted,
                      ),
                      onPressed: () => setState(() => _hidden = !_hidden),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- رأس الشاشة مع زر رجوع ----------
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
      child: Row(
        children: [
          const AppBackButton(),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: context.text.title)),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// عنوان التبويبات الرئيسية.
class TabTitle extends StatelessWidget {
  const TabTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      child: Text(title, style: context.text.h1),
    );
  }
}

// ---------- شريط ثابت تحت ----------
class BottomPanel extends StatelessWidget {
  const BottomPanel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      decoration: BoxDecoration(
        color: context.colors.background,
        border: Border(top: BorderSide(color: context.colors.line)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

// ---------- زر اختيار (قسم، مقاس، لغة...) ----------
class ChoiceButton extends StatelessWidget {
  const ChoiceButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed; // null: مش متاح

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected, // قارئ الشاشة بيقول "محدد"
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(52, 44),
          backgroundColor: selected ? c.ink : c.soft,
          foregroundColor: selected ? c.onInk : c.ink,
          disabledBackgroundColor: c.soft,
          disabledForegroundColor: c.muted,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: buttonTextStyle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            decoration: onPressed == null ? TextDecoration.lineThrough : null,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (final category in categories)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceButton(
                label: context.tr('cat_$category'),
                selected: category == selected,
                onPressed: () => onSelected(category),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------- اختيار الكمية ----------
class QuantityPicker extends StatelessWidget {
  const QuantityPicker({
    super.key,
    required this.quantity,
    required this.onChanged,
    this.max = maxPerItem,
  });

  final int quantity;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SquareIconButton(
          icon: Icons.remove,
          tooltip: context.tr('fewer'),
          onPressed: quantity > 1 ? () => onChanged(quantity - 1) : null,
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: context.text.price,
          ),
        ),
        SquareIconButton(
          icon: Icons.add,
          tooltip: context.tr('more'),
          onPressed: quantity < max ? () => onChanged(quantity + 1) : null,
        ),
      ],
    );
  }
}

// ---------- ملخص الأسعار ----------
class PriceSummary extends StatelessWidget {
  const PriceSummary({
    super.key,
    required this.subtotal,
    required this.shipping,
    this.leftForFree,
    this.discount = 0,
  });

  final int subtotal;
  final int? shipping; // null: المنطقة لسا مش مختارة
  final int? leftForFree; // كم ضايل ليصير التوصيل مجاني
  final int discount;

  Widget _row(BuildContext context, String key, String value, bool bold) {
    final c = context.colors;
    final style = TextStyle(
      fontSize: bold ? 18 : 15,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
      color: c.ink,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            context.tr(key),
            style: style.copyWith(color: bold ? c.ink : c.muted),
          ),
          Text(value, style: style),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fee = shipping;
    final left = leftForFree;
    return Column(
      children: [
        _row(context, 'subtotal', money(subtotal), false),
        if (discount > 0)
          _row(context, 'discount', '\u200E-${money(discount)}', false),
        _row(
          context,
          'shipping',
          switch (fee) {
            null => context.tr('at_checkout'),
            0 => context.tr('free'),
            _ => money(fee),
          },
          false,
        ),
        if (left != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  size: 20,
                  color: context.colors.accent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('free_left', {'price': money(left)}),
                    style: context.text.label
                        .copyWith(color: context.colors.accent),
                  ),
                ),
              ],
            ),
          ),
        if (fee != null) _row(context, 'total', money(subtotal - discount + fee), true),
      ],
    );
  }
}

// ---------- صورة منتج ----------
// من قاعدة البيانات أو النت إذا في رابط، وإلا من assets. وإذا ما زبطت بتظهر أيقونة بدل خطأ أحمر.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    this.width,
    this.height,
    this.semanticLabel,
  });

  final Product product;
  final double? width;
  final double? height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final url = product.imageUrl;
    if (url.isEmpty) return _build(context, AssetImage(product.image));
    if (!PhotoService.isStored(url)) return _build(context, NetworkImage(url));

    // صورة رفعها المدير: بنحمّلها أول مرة، وبعدها بتضل جاهزة.
    return FutureBuilder<Uint8List>(
      key: ValueKey(url),
      future: PhotoService.instance.load(url),
      initialData: PhotoService.instance.cached(url),
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes != null) return _build(context, MemoryImage(bytes));
        return _placeholder(context, showIcon: snapshot.hasError);
      },
    );
  }

  Widget _placeholder(BuildContext context, {required bool showIcon}) =>
      Container(
        width: width,
        height: height,
        color: context.colors.soft,
        child: showIcon
            ? Icon(Icons.checkroom, color: context.colors.muted)
            : null,
      );

  Widget _build(BuildContext context, ImageProvider image) {
    return Image(
      image: image,
      width: width,
      height: height,
      fit: BoxFit.cover,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      errorBuilder: (context, error, stackTrace) =>
          _placeholder(context, showIcon: true),
    );
  }
}

// ---------- صورة منتج صغيرة ----------
class ProductThumb extends StatelessWidget {
  const ProductThumb({
    super.key,
    required this.product,
    this.width = 96,
    this.height = 96,
  });

  final Product product;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ProductImage(
        product: product,
        width: width,
        height: height,
        semanticLabel: context.productName(product),
      ),
    );
  }
}

// ---------- حالة الطلب ----------
class StatusTag extends StatelessWidget {
  const StatusTag({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    // لكل حالة: خلفية ونص للفاتح، وخلفية ونص لليلي.
    const palette = {
      OrderStatus.preparing: [0xFFFBE8BC, 0xFF6B4700, 0xFF4A3808, 0xFFFBD98A],
      OrderStatus.onTheWay: [0xFFD9E6F5, 0xFF234E7A, 0xFF1C3650, 0xFFAED0F2],
      OrderStatus.delivered: [0xFFD5EBE3, 0xFF226455, 0xFF17402F, 0xFF9FDCC4],
      OrderStatus.cancelled: [0xFFEFE8EA, 0xFF5A4D53, 0xFF3A2F34, 0xFFCDBFC5],
    };
    final dark = Theme.of(context).brightness == Brightness.dark;
    final colors = palette[status]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Color(colors[dark ? 2 : 0]),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        context.tr('st_${status.name}'),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(colors[dark ? 3 : 1]),
        ),
      ),
    );
  }
}

// ---------- شاشة فاضية أو خطأ ----------
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.image,
    this.icon,
    this.buttonLabel,
    this.onPressed,
  });

  final String title;
  final String message;
  final String? image;
  final IconData? icon;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            if (icon != null) Icon(icon, size: 56, color: context.colors.muted),
            if (image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  image!,
                  width: 180,
                  height: 216,
                  excludeFromSemantics: true,
                ),
              ),
            const SizedBox(height: 20),
            Text(title, textAlign: TextAlign.center, style: context.text.title),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: context.text.body),
            if (buttonLabel != null) ...[
              const SizedBox(height: 20),
              AppButton(label: buttonLabel!, onPressed: onPressed),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------- نافذة تأكيد ----------
// بترجع true إذا المستخدم وافق.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: context.colors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.title),
            const SizedBox(height: 12),
            Text(message, style: context.text.body),
            const SizedBox(height: 20),
            AppButton(
              label: confirmLabel,
              onPressed: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: 10),
            AppButton(
              label: cancelLabel,
              outlined: true,
              onPressed: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
  }
}
