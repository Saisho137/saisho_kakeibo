import 'package:material_ui/material_ui.dart';

/// Theme of an icon, used to group the icon picker.
enum IconGroup {
  food,
  transport,
  home,
  health,
  shopping,
  leisure,
  education,
  finance,
  people,
  other,
}

/// An icon of the catalog with the color suggested when it is picked.
@immutable
final class CatalogIcon {
  const new({
    required this.key,
    required this.icon,
    required this.color,
    required this.group,
  });

  /// Stable key stored in the database, such as `restaurant`.
  final String key;
  final IconData icon;
  final Color color;
  final IconGroup group;
}

/// Closed catalog of the icons that categories, accounts and debts can use
/// (RT-13). The database stores the [CatalogIcon.key]; every [IconData] here
/// is constant so release builds keep these glyphs after icon tree-shaking.
abstract final class IconCatalog {
  /// Icon used for unknown keys and for Uncategorized.
  static const String fallbackKey = 'help';

  static const List<CatalogIcon> all = [
    // Food
    CatalogIcon(
      key: 'restaurant',
      icon: Icons.restaurant_outlined,
      color: _sage,
      group: IconGroup.food,
    ),
    CatalogIcon(
      key: 'local_pizza',
      icon: Icons.local_pizza_outlined,
      color: _coral,
      group: IconGroup.food,
    ),
    CatalogIcon(
      key: 'fastfood',
      icon: Icons.fastfood_outlined,
      color: _gold,
      group: IconGroup.food,
    ),
    CatalogIcon(
      key: 'local_cafe',
      icon: Icons.local_cafe_outlined,
      color: _tan,
      group: IconGroup.food,
    ),
    CatalogIcon(
      key: 'local_bar',
      icon: Icons.local_bar_outlined,
      color: _apricot,
      group: IconGroup.food,
    ),
    CatalogIcon(
      key: 'lunch_dining',
      icon: Icons.lunch_dining_outlined,
      color: _apricot,
      group: IconGroup.food,
    ),
    CatalogIcon(
      key: 'shopping_cart',
      icon: Icons.shopping_cart_outlined,
      color: _mint,
      group: IconGroup.food,
    ),
    CatalogIcon(
      key: 'shopping_basket',
      icon: Icons.shopping_basket_outlined,
      color: _rose,
      group: IconGroup.food,
    ),
    CatalogIcon(
      key: 'bakery_dining',
      icon: Icons.bakery_dining_outlined,
      color: _tan,
      group: IconGroup.food,
    ),
    CatalogIcon(
      key: 'icecream',
      icon: Icons.icecream_outlined,
      color: _rose,
      group: IconGroup.food,
    ),
    CatalogIcon(
      key: 'delivery_dining',
      icon: Icons.delivery_dining_outlined,
      color: _brick,
      group: IconGroup.food,
    ),
    // Transport
    CatalogIcon(
      key: 'directions_car',
      icon: Icons.directions_car_outlined,
      color: _slate,
      group: IconGroup.transport,
    ),
    CatalogIcon(
      key: 'local_gas_station',
      icon: Icons.local_gas_station_outlined,
      color: _brick,
      group: IconGroup.transport,
    ),
    CatalogIcon(
      key: 'local_parking',
      icon: Icons.local_parking_outlined,
      color: _cobalt,
      group: IconGroup.transport,
    ),
    CatalogIcon(
      key: 'toll',
      icon: Icons.toll_outlined,
      color: _slate,
      group: IconGroup.transport,
    ),
    CatalogIcon(
      key: 'directions_bus',
      icon: Icons.directions_bus_outlined,
      color: _jade,
      group: IconGroup.transport,
    ),
    CatalogIcon(
      key: 'local_taxi',
      icon: Icons.local_taxi_outlined,
      color: _gold,
      group: IconGroup.transport,
    ),
    CatalogIcon(
      key: 'two_wheeler',
      icon: Icons.two_wheeler_outlined,
      color: _coral,
      group: IconGroup.transport,
    ),
    CatalogIcon(
      key: 'flight',
      icon: Icons.flight_outlined,
      color: _azure,
      group: IconGroup.transport,
    ),
    CatalogIcon(
      key: 'train',
      icon: Icons.train_outlined,
      color: _coral,
      group: IconGroup.transport,
    ),
    CatalogIcon(
      key: 'car_repair',
      icon: Icons.car_repair_outlined,
      color: _slate,
      group: IconGroup.transport,
    ),
    // Home
    CatalogIcon(
      key: 'home',
      icon: Icons.home_outlined,
      color: _sky,
      group: IconGroup.home,
    ),
    CatalogIcon(
      key: 'apartment',
      icon: Icons.apartment_outlined,
      color: _cobalt,
      group: IconGroup.home,
    ),
    CatalogIcon(
      key: 'bolt',
      icon: Icons.bolt_outlined,
      color: _gold,
      group: IconGroup.home,
    ),
    CatalogIcon(
      key: 'water_drop',
      icon: Icons.water_drop_outlined,
      color: _azure,
      group: IconGroup.home,
    ),
    CatalogIcon(
      key: 'wifi',
      icon: Icons.wifi_outlined,
      color: _sky,
      group: IconGroup.home,
    ),
    CatalogIcon(
      key: 'phone_android',
      icon: Icons.phone_android_outlined,
      color: _slate,
      group: IconGroup.home,
    ),
    CatalogIcon(
      key: 'local_laundry_service',
      icon: Icons.local_laundry_service_outlined,
      color: _aqua,
      group: IconGroup.home,
    ),
    CatalogIcon(
      key: 'chair',
      icon: Icons.chair_outlined,
      color: _tan,
      group: IconGroup.home,
    ),
    CatalogIcon(
      key: 'cleaning_services',
      icon: Icons.cleaning_services_outlined,
      color: _aqua,
      group: IconGroup.home,
    ),
    CatalogIcon(
      key: 'build',
      icon: Icons.build_outlined,
      color: _stone,
      group: IconGroup.home,
    ),
    CatalogIcon(
      key: 'sell',
      icon: Icons.sell_outlined,
      color: _mustard,
      group: IconGroup.home,
    ),
    CatalogIcon(
      key: 'call',
      icon: Icons.call_outlined,
      color: _lavender,
      group: IconGroup.home,
    ),
    // Health
    CatalogIcon(
      key: 'medical_services',
      icon: Icons.medical_services_outlined,
      color: _brick,
      group: IconGroup.health,
    ),
    CatalogIcon(
      key: 'local_pharmacy',
      icon: Icons.local_pharmacy_outlined,
      color: _mint,
      group: IconGroup.health,
    ),
    CatalogIcon(
      key: 'device_thermostat',
      icon: Icons.device_thermostat_outlined,
      color: _brick,
      group: IconGroup.health,
    ),
    CatalogIcon(
      key: 'soap',
      icon: Icons.soap_outlined,
      color: _steel,
      group: IconGroup.health,
    ),
    CatalogIcon(
      key: 'fitness_center',
      icon: Icons.fitness_center_outlined,
      color: _coral,
      group: IconGroup.health,
    ),
    CatalogIcon(
      key: 'spa',
      icon: Icons.spa_outlined,
      color: _rose,
      group: IconGroup.health,
    ),
    CatalogIcon(
      key: 'content_cut',
      icon: Icons.content_cut_outlined,
      color: _orchid,
      group: IconGroup.health,
    ),
    CatalogIcon(
      key: 'favorite',
      icon: Icons.favorite_border,
      color: _brick,
      group: IconGroup.health,
    ),
    CatalogIcon(
      key: 'psychology',
      icon: Icons.psychology_outlined,
      color: _lavender,
      group: IconGroup.health,
    ),
    CatalogIcon(
      key: 'pets',
      icon: Icons.pets_outlined,
      color: _mint,
      group: IconGroup.health,
    ),
    // Shopping
    CatalogIcon(
      key: 'checkroom',
      icon: Icons.checkroom_outlined,
      color: _orchid,
      group: IconGroup.shopping,
    ),
    CatalogIcon(
      key: 'shopping_bag',
      icon: Icons.shopping_bag_outlined,
      color: _lavender,
      group: IconGroup.shopping,
    ),
    CatalogIcon(
      key: 'devices',
      icon: Icons.devices_outlined,
      color: _aqua,
      group: IconGroup.shopping,
    ),
    CatalogIcon(
      key: 'card_giftcard',
      icon: Icons.card_giftcard_outlined,
      color: _dustyPink,
      group: IconGroup.shopping,
    ),
    CatalogIcon(
      key: 'diamond',
      icon: Icons.diamond_outlined,
      color: _aqua,
      group: IconGroup.shopping,
    ),
    CatalogIcon(
      key: 'local_mall',
      icon: Icons.local_mall_outlined,
      color: _orchid,
      group: IconGroup.shopping,
    ),
    // Leisure
    CatalogIcon(
      key: 'movie',
      icon: Icons.movie_outlined,
      color: _lavender,
      group: IconGroup.leisure,
    ),
    CatalogIcon(
      key: 'sports_esports',
      icon: Icons.sports_esports_outlined,
      color: _cobalt,
      group: IconGroup.leisure,
    ),
    CatalogIcon(
      key: 'music_note',
      icon: Icons.music_note_outlined,
      color: _rose,
      group: IconGroup.leisure,
    ),
    CatalogIcon(
      key: 'theaters',
      icon: Icons.theaters_outlined,
      color: _orchid,
      group: IconGroup.leisure,
    ),
    CatalogIcon(
      key: 'celebration',
      icon: Icons.celebration_outlined,
      color: _apricot,
      group: IconGroup.leisure,
    ),
    CatalogIcon(
      key: 'beach_access',
      icon: Icons.beach_access_outlined,
      color: _azure,
      group: IconGroup.leisure,
    ),
    CatalogIcon(
      key: 'sports_soccer',
      icon: Icons.sports_soccer_outlined,
      color: _seafoam,
      group: IconGroup.leisure,
    ),
    CatalogIcon(
      key: 'directions_run',
      icon: Icons.directions_run_outlined,
      color: _seafoam,
      group: IconGroup.leisure,
    ),
    CatalogIcon(
      key: 'live_tv',
      icon: Icons.live_tv_outlined,
      color: _brick,
      group: IconGroup.leisure,
    ),
    CatalogIcon(
      key: 'hiking',
      icon: Icons.hiking_outlined,
      color: _sage,
      group: IconGroup.leisure,
    ),
    // Education
    CatalogIcon(
      key: 'school',
      icon: Icons.school_outlined,
      color: _jade,
      group: IconGroup.education,
    ),
    CatalogIcon(
      key: 'menu_book',
      icon: Icons.menu_book_outlined,
      color: _tan,
      group: IconGroup.education,
    ),
    CatalogIcon(
      key: 'laptop',
      icon: Icons.laptop_outlined,
      color: _slate,
      group: IconGroup.education,
    ),
    CatalogIcon(
      key: 'museum',
      icon: Icons.museum_outlined,
      color: _lavender,
      group: IconGroup.education,
    ),
    CatalogIcon(
      key: 'palette',
      icon: Icons.palette_outlined,
      color: _rose,
      group: IconGroup.education,
    ),
    CatalogIcon(
      key: 'language',
      icon: Icons.language_outlined,
      color: _jade,
      group: IconGroup.education,
    ),
    // Finance
    CatalogIcon(
      key: 'payments',
      icon: Icons.payments_outlined,
      color: _mint,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'work',
      icon: Icons.work_outline,
      color: _tan,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'attach_money',
      icon: Icons.attach_money_outlined,
      color: _mint,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'monetization_on',
      icon: Icons.monetization_on_outlined,
      color: _gold,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'savings',
      icon: Icons.savings_outlined,
      color: _rose,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'account_balance',
      icon: Icons.account_balance_outlined,
      color: _cobalt,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'account_balance_wallet',
      icon: Icons.account_balance_wallet_outlined,
      color: _mint,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'credit_card',
      icon: Icons.credit_card_outlined,
      color: _sky,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'trending_up',
      icon: Icons.trending_up_outlined,
      color: _jade,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'trending_down',
      icon: Icons.trending_down_outlined,
      color: _brick,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'currency_exchange',
      icon: Icons.currency_exchange_outlined,
      color: _aqua,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'swap_horiz',
      icon: Icons.swap_horiz_outlined,
      color: _slate,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'local_atm',
      icon: Icons.local_atm_outlined,
      color: _sage,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'request_quote',
      icon: Icons.request_quote_outlined,
      color: _coral,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'handshake',
      icon: Icons.handshake_outlined,
      color: _apricot,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'percent',
      icon: Icons.percent_outlined,
      color: _brick,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'receipt_long',
      icon: Icons.receipt_long_outlined,
      color: _slate,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'redeem',
      icon: Icons.redeem_outlined,
      color: _orchid,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'price_check',
      icon: Icons.price_check_outlined,
      color: _jade,
      group: IconGroup.finance,
    ),
    CatalogIcon(
      key: 'money_off',
      icon: Icons.money_off_outlined,
      color: _stone,
      group: IconGroup.finance,
    ),
    // People
    CatalogIcon(
      key: 'child_care',
      icon: Icons.child_care_outlined,
      color: _rose,
      group: IconGroup.people,
    ),
    CatalogIcon(
      key: 'family_restroom',
      icon: Icons.family_restroom_outlined,
      color: _apricot,
      group: IconGroup.people,
    ),
    CatalogIcon(
      key: 'volunteer_activism',
      icon: Icons.volunteer_activism_outlined,
      color: _brick,
      group: IconGroup.people,
    ),
    CatalogIcon(
      key: 'people',
      icon: Icons.people_outlined,
      color: _sky,
      group: IconGroup.people,
    ),
    // Other
    CatalogIcon(
      key: 'help',
      icon: Icons.help_outline,
      color: _stone,
      group: IconGroup.other,
    ),
    CatalogIcon(
      key: 'more_horiz',
      icon: Icons.more_horiz_outlined,
      color: _stone,
      group: IconGroup.other,
    ),
    CatalogIcon(
      key: 'label',
      icon: Icons.label_outlined,
      color: _slate,
      group: IconGroup.other,
    ),
    CatalogIcon(
      key: 'star',
      icon: Icons.star_border,
      color: _gold,
      group: IconGroup.other,
    ),
  ];

  static final Map<String, CatalogIcon> _byKey = {
    for (final icon in all) icon.key: icon,
  };

  /// The icon for [key], or the fallback when the key is unknown.
  static CatalogIcon resolve(String key) => _byKey[key] ?? _byKey[fallbackKey]!;

  static bool contains(String key) => _byKey.containsKey(key);

  /// Icons of [group], in catalog order.
  static List<CatalogIcon> inGroup(IconGroup group) => [
    for (final icon in all)
      if (icon.group == group) icon,
  ];

  /// Colors offered when the user changes an icon's suggested color:
  /// Monefy's soft, slightly dusty tones instead of Material's primaries
  /// (10g), hue by hue. Line icons and text in them are made readable on
  /// the surface with `AppTokens.readable`.
  static const List<Color> palette = [
    _brick,
    _coral,
    _rose,
    _dustyPink,
    _orchid,
    _lavender,
    _cobalt,
    _sky,
    _azure,
    _steel,
    _slate,
    _aqua,
    _jade,
    _mint,
    _seafoam,
    _sage,
    _mustard,
    _gold,
    _apricot,
    _tan,
    _stone,
  ];

  static const Color _brick = Color(0xFFC94A4A);
  static const Color _coral = Color(0xFFDB6F6A);
  static const Color _rose = Color(0xFFE07C9E);
  static const Color _dustyPink = Color(0xFFC8A5B2);
  static const Color _orchid = Color(0xFFA066BE);
  static const Color _lavender = Color(0xFF9C82B4);
  static const Color _cobalt = Color(0xFF4A5FB8);
  static const Color _sky = Color(0xFF5E9CC8);
  static const Color _azure = Color(0xFF4FAFD6);
  static const Color _steel = Color(0xFF5A7896);
  static const Color _slate = Color(0xFF5E6E80);
  static const Color _aqua = Color(0xFF2BC9B4);
  static const Color _jade = Color(0xFF34B38A);
  static const Color _mint = Color(0xFF5DAE87);
  static const Color _seafoam = Color(0xFF7EB3A6);
  static const Color _sage = Color(0xFF6F9E80);
  static const Color _mustard = Color(0xFFC9A227);
  static const Color _gold = Color(0xFFD29B20);
  static const Color _apricot = Color(0xFFE0A148);
  static const Color _tan = Color(0xFFB0916A);
  static const Color _stone = Color(0xFF7D7A75);
}
