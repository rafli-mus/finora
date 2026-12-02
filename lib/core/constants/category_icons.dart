import 'package:material_ui/material_ui.dart';

/// Ikon kategori disimpan di database sebagai *key* string, lalu dipetakan
/// ke [IconData] konstan di sini. Pendekatan ini menjaga *icon tree shaking*
/// pada build rilis tetap berjalan.
abstract final class CategoryIcons {
  static const String fallbackKey = 'category';

  static const Map<String, IconData> all = {
    // Pemasukan
    'payments': Icons.payments_outlined,
    'wallet': Icons.account_balance_wallet_outlined,
    'storefront': Icons.storefront_outlined,
    'laptop': Icons.laptop_mac_outlined,
    'school': Icons.school_outlined,
    'emoji_events': Icons.emoji_events_outlined,
    'gift': Icons.card_giftcard_outlined,
    'savings': Icons.savings_outlined,
    'work': Icons.work_outline,
    // Pengeluaran
    'restaurant': Icons.restaurant_outlined,
    'coffee': Icons.local_cafe_outlined,
    'motorcycle': Icons.two_wheeler_outlined,
    'bus': Icons.directions_bus_outlined,
    'gas': Icons.local_gas_station_outlined,
    'parking': Icons.local_parking_outlined,
    'shopping_bag': Icons.shopping_bag_outlined,
    'cart': Icons.shopping_cart_outlined,
    'book': Icons.menu_book_outlined,
    'wifi': Icons.wifi,
    'phone': Icons.phone_android_outlined,
    'bolt': Icons.bolt_outlined,
    'water': Icons.water_drop_outlined,
    'home': Icons.home_outlined,
    'health': Icons.medical_services_outlined,
    'movie': Icons.movie_outlined,
    'game': Icons.sports_esports_outlined,
    'charity': Icons.volunteer_activism_outlined,
    'mosque': Icons.mosque_outlined,
    'child': Icons.child_care_outlined,
    'pets': Icons.pets_outlined,
    'clothes': Icons.checkroom_outlined,
    'fitness': Icons.fitness_center_outlined,
    'travel': Icons.flight_outlined,
    'celebration': Icons.celebration_outlined,
    'receipt': Icons.receipt_long_outlined,
    'more': Icons.more_horiz,
    'category': Icons.category_outlined,
  };

  static IconData of(String key) => all[key] ?? Icons.category_outlined;
}
