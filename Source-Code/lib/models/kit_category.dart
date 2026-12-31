import 'package:material_ui/material_ui.dart';

/// Represents an emergency kit category with readiness progress.
class KitCategory {
  const KitCategory({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.packedItems,
    required this.totalItems,
    required this.sampleItems,
  });

  final String id;
  final String name;
  final String subtitle;
  final IconData icon;
  final int packedItems;
  final int totalItems;
  final List<String> sampleItems;

  double get progress => totalItems == 0 ? 0 : packedItems / totalItems;
  int get percent => (progress * 100).round();

  static const List<KitCategory> defaults = [
    KitCategory(
      id: 'food',
      name: 'Food',
      subtitle: 'Non-perishable meals',
      icon: Icons.restaurant_rounded,
      packedItems: 4,
      totalItems: 6,
      sampleItems: ['Canned beans', 'Energy bars', 'Dried fruit', 'Manual can opener'],
    ),
    KitCategory(
      id: 'water',
      name: 'Water',
      subtitle: 'Drinking & purification',
      icon: Icons.water_drop_rounded,
      packedItems: 3,
      totalItems: 4,
      sampleItems: ['Bottled water (3-day)', 'Purification tablets', 'Collapsible jug'],
    ),
    KitCategory(
      id: 'first_aid',
      name: 'First Aid',
      subtitle: 'Medical essentials',
      icon: Icons.medical_services_rounded,
      packedItems: 5,
      totalItems: 6,
      sampleItems: ['Bandages', 'Antiseptic wipes', 'Pain relievers', 'Thermometer'],
    ),
    KitCategory(
      id: 'documents',
      name: 'Documents',
      subtitle: 'IDs & emergency copies',
      icon: Icons.description_rounded,
      packedItems: 2,
      totalItems: 4,
      sampleItems: ['ID copies', 'Insurance papers', 'Medical records', 'USB backup'],
    ),
    KitCategory(
      id: 'communication',
      name: 'Communication',
      subtitle: 'Power & radio alerts',
      icon: Icons.cell_tower_rounded,
      packedItems: 2,
      totalItems: 3,
      sampleItems: ['Power bank', 'Hand-crank radio', 'Contact list'],
    ),
    KitCategory(
      id: 'clothing',
      name: 'Clothing',
      subtitle: 'Warmth & rain gear',
      icon: Icons.checkroom_rounded,
      packedItems: 3,
      totalItems: 5,
      sampleItems: ['Rain poncho', 'Warm blanket', 'Extra socks', 'Sturdy shoes'],
    ),
    KitCategory(
      id: 'hygiene',
      name: 'Hygiene',
      subtitle: 'Sanitation & care',
      icon: Icons.clean_hands_rounded,
      packedItems: 3,
      totalItems: 4,
      sampleItems: ['Hand sanitizer', 'Wet wipes', 'Toothbrush kit', 'Garbage bags'],
    ),
  ];
}
