import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../services/store_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import 'common.dart';

// لما ينضغط منتج بنبعت معه heroTag، عشان الصورة "تطير" لشاشة التفاصيل.
typedef OpenProduct = void Function(Product product, String heroTag);

// زر القلب، بيكبر وبيصغر لما ينضغط.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.product,
    required this.onChanged,
  });

  final Product product;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final store = StoreService.instance;
    final favorite = store.isFavorite(product);
    return IconButton(
      tooltip: context.tr(favorite ? 'fav_remove' : 'fav_add'),
      onPressed: () {
        HapticFeedback.lightImpact(); // هزة خفيفة
        store.toggleFavorite(product);
        onChanged();
      },
      style: IconButton.styleFrom(backgroundColor: context.colors.surface),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOutBack,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          favorite ? Icons.favorite : Icons.favorite_border,
          // المفتاح بيخبر AnimatedSwitcher إن الأيقونة تغيرت.
          key: ValueKey(favorite),
          size: 20,
          color: context.colors.accent,
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.heroPrefix,
    required this.onOpen,
    required this.onChanged,
  });

  final Product product;
  final String heroPrefix; // بيميّز نفس المنتج إذا ظهر بأكثر من تبويب
  final OpenProduct onOpen;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final tag = '$heroPrefix-${product.id}';
    return GestureDetector(
      onTap: () => onOpen(product, tag),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Hero(
                    tag: tag,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: ProductImage(product: product),
                    ),
                  ),
                ),
                if (product.soldOut)
                  PositionedDirectional(
                    bottom: 8,
                    start: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        context.tr('sold_out'),
                        style: context.text.label.copyWith(fontSize: 13),
                      ),
                    ),
                  ),
                PositionedDirectional(
                  top: 4,
                  end: 4,
                  child: FavoriteButton(product: product, onChanged: onChanged),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.productName(product),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.item.copyWith(fontSize: 15),
          ),
          Text(
            money(product.price),
            style: context.text.price.copyWith(
              fontSize: 15,
              color: context.colors.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    required this.heroPrefix,
    required this.onOpen,
    required this.onChanged,
  });

  final List<Product> products;
  final String heroPrefix;
  final OpenProduct onOpen;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      // الشبكة جوا ListView، فبنوقف السكرول تبعها وبتاخد طولها بس.
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260, // على التابلت بيصيروا أكثر من عمودين
        crossAxisSpacing: 14,
        mainAxisSpacing: 18,
        mainAxisExtent: 264,
      ),
      itemBuilder: (context, index) => ProductCard(
        product: products[index],
        heroPrefix: heroPrefix,
        onOpen: onOpen,
        onChanged: onChanged,
      ),
    );
  }
}
