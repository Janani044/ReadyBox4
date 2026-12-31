/// Represents a single supply item in the ReadyBox emergency checklist.
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    required this.category,
    this.isPacked = false,
  });

  final String id;
  final String title;
  final String category;
  final bool isPacked;

  static const List<String> categories = [
    'Food',
    'Water',
    'First Aid',
    'Documents',
    'Communication',
    'Clothing',
    'Hygiene',
  ];

  ChecklistItem copyWith({
    String? title,
    String? category,
    bool? isPacked,
  }) {
    return ChecklistItem(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      isPacked: isPacked ?? this.isPacked,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'isPacked': isPacked,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      isPacked: json['isPacked'] as bool? ?? false,
    );
  }

  static const List<ChecklistItem> defaults = [
    ChecklistItem(id: 'water_3day', title: 'Bottled water (3-day supply)', category: 'Water'),
    ChecklistItem(id: 'water_tabs', title: 'Water purification tablets', category: 'Water'),
    ChecklistItem(id: 'canned_food', title: 'Non-perishable canned food', category: 'Food'),
    ChecklistItem(id: 'can_opener', title: 'Manual can opener', category: 'Food'),
    ChecklistItem(id: 'first_aid_kit', title: 'Bandages & antiseptic wipes', category: 'First Aid'),
    ChecklistItem(id: 'pain_relief', title: 'Prescription & pain relievers', category: 'First Aid'),
    ChecklistItem(id: 'id_copies', title: 'Copies of ID & insurance', category: 'Documents'),
    ChecklistItem(id: 'power_bank', title: 'Charged power bank', category: 'Communication'),
    ChecklistItem(id: 'radio', title: 'Battery or hand-crank radio', category: 'Communication'),
    ChecklistItem(id: 'rain_poncho', title: 'Rain poncho & warm blanket', category: 'Clothing'),
    ChecklistItem(id: 'sanitizer', title: 'Hand sanitizer & wet wipes', category: 'Hygiene'),
    ChecklistItem(id: 'hygiene_kit', title: 'Toothbrush & personal care kit', category: 'Hygiene'),
  ];
}
