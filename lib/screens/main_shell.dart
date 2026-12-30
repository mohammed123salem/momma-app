import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/store_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';
import '../widgets/skeleton.dart';
import 'orders/payment_screen.dart';
import 'profile/profile_screen.dart';
import 'shop/cart_screen.dart';
import 'shop/favorites_screen.dart';
import 'shop/home_screen.dart';
import 'shop/product_details_screen.dart';
import 'shop/search_screen.dart';

// مراحل التحميل. كل شاشة بتجيب بيانات لازم تتعامل مع الثلاثة.
enum LoadState { loading, ready, failed }

// الشاشة الأم: بتحمّل البيانات، وفيها الشريط السفلي والتبويبات.
// أي تبويب بيغيّر إشي بينادي _refresh، فبيتحدّث الكل مع بعض.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _home = 0;
  static const _search = 1;
  static const _favorites = 2;
  static const _cart = 3;

  int _index = _home;
  LoadState _state = LoadState.loading;
  late final StreamSubscription<RemoteMessage> _messages;

  @override
  void initState() {
    super.initState();
    _load();
    unawaited(NotificationService.instance.refresh());
    // أندرويد ما بيعرض الإشعار والتطبيق مفتوح، فبنعرضه إحنا كرسالة.
    _messages = FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (!mounted || notification == null) return;
      showMessage(
        context,
        [notification.title, notification.body].nonNulls.join('\n'),
      );
    });
  }

  @override
  void dispose() {
    _messages.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await AuthService.instance.loadProfile();
      await StoreService.instance.load(data);
      if (mounted) setState(() => _state = LoadState.ready);
    } catch (_) {
      if (!mounted) return;
      // المتجر مفتوح وفشل التحديث بس: بنخلّيه مفتوح وبنعرض رسالة.
      if (_state == LoadState.ready) {
        showMessage(context, context.tr('network_error'));
      } else {
        setState(() => _state = LoadState.failed);
      }
    }
  }

  void _retry() {
    setState(() => _state = LoadState.loading);
    _load();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _goTo(int index) => setState(() => _index = index);

  Future<void> _openProduct(Product product, String heroTag) async {
    // بترجع true إذا المستخدم أضاف للسلة.
    final added = await openScreen<bool>(
      context,
      ProductDetailsScreen(product: product, heroTag: heroTag),
    );
    if (!mounted) return;
    setState(() {
      if (added == true) _index = _cart;
    });
  }

  Future<void> _openPayment() async {
    final ordered = await openScreen<bool>(context, const PaymentScreen());
    if (!mounted) return;
    setState(() {
      if (ordered == true) _index = _home;
    });
    if (ordered == true) _load(); // الكميات تغيرت بعد الطلب
  }

  Widget _buildBody() {
    switch (_state) {
      case LoadState.loading:
        return const ShopSkeleton();
      case LoadState.failed:
        return EmptyState(
          icon: Icons.cloud_off_outlined,
          title: context.tr('load_failed'),
          message: context.tr('load_failed_text'),
          buttonLabel: context.tr('retry'),
          onPressed: _retry,
        );
      case LoadState.ready:
        // IndexedStack بيحافظ على كل تبويب: مكان السكرول، وكلمة البحث...
        return IndexedStack(
          index: _index,
          sizing: StackFit.expand,
          children: [
            HomeScreen(
              onOpen: _openProduct,
              onChanged: _refresh,
              onSearch: () => _goTo(_search),
              onReload: _load,
            ),
            SearchScreen(onOpen: _openProduct, onChanged: _refresh),
            FavoritesScreen(
              onOpen: _openProduct,
              onChanged: _refresh,
              onBrowse: () => _goTo(_home),
            ),
            CartScreen(
              onChanged: _refresh,
              onCheckout: _openPayment,
              onBrowse: () => _goTo(_home),
            ),
            ProfileScreen(
              onFavorites: () => _goTo(_favorites),
              onReload: _load,
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = StoreService.instance.cartCount;

    NavigationDestination tab(String key, IconData icon, IconData active) {
      return NavigationDestination(
        icon: Icon(icon),
        selectedIcon: Icon(active),
        label: context.tr(key),
      );
    }

    // الرقم الصغير فوق أيقونة السلة.
    Widget cartIcon(IconData icon) => Badge(
          isLabelVisible: _state == LoadState.ready && count > 0,
          backgroundColor: context.colors.primary,
          textColor: Colors.white,
          label: Text('$count'),
          child: Icon(icon),
        );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: KeyedSubtree(key: ValueKey(_state), child: _buildBody()),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: [
          tab('home', Icons.home_outlined, Icons.home),
          tab('search', Icons.search, Icons.search),
          tab('favorites', Icons.favorite_border, Icons.favorite),
          NavigationDestination(
            icon: cartIcon(Icons.shopping_bag_outlined),
            selectedIcon: cartIcon(Icons.shopping_bag),
            label: context.tr('cart'),
          ),
          tab('profile', Icons.person_outline, Icons.person),
        ],
      ),
    );
  }
}
