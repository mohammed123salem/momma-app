import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../services/store_service.dart';
import '../../widgets/common.dart';
import '../../widgets/product_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.onOpen,
    required this.onChanged,
    required this.onBrowse,
  });

  final OpenProduct onOpen;
  final VoidCallback onChanged;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final favorites = StoreService.instance.favorites;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabTitle(context.tr('favorites')),
        Expanded(
          child: favorites.isEmpty
              ? EmptyState(
                  title: context.tr('no_favorites'),
                  message: context.tr('no_favorites_text'),
                  image: 'assets/images/stitch_tee.png',
                  buttonLabel: context.tr('browse'),
                  onPressed: onBrowse,
                )
              : ListView(
                  primary: false,
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    ProductGrid(
                      products: favorites,
                      heroPrefix: 'favorites',
                      onOpen: onOpen,
                      onChanged: onChanged,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
