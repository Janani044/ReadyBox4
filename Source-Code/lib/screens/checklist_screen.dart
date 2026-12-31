import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/checklist_item.dart';
import '../theme/app_theme.dart';

/// Interactive emergency checklist with add, edit, delete, packed status, and local storage.
class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  static const String itemsStorageKey = 'readybox_checklist_items';

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  List<ChecklistItem> _items = ChecklistItem.defaults;
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(ChecklistScreen.itemsStorageKey);
    if (raw == null || raw.isEmpty) return;

    final decoded = jsonDecode(raw) as List<dynamic>;
    if (!mounted) return;
    setState(() {
      _items = decoded
          .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  Future<void> _saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_items.map((item) => item.toJson()).toList());
    await prefs.setString(ChecklistScreen.itemsStorageKey, encoded);
  }

  Future<void> _toggleItem(String id, bool isPacked) async {
    setState(() {
      _items = _items
          .map((item) => item.id == id ? item.copyWith(isPacked: isPacked) : item)
          .toList();
    });
    await _saveItems();
  }

  Future<void> _showItemDialog({ChecklistItem? existing}) async {
    final result = await showDialog<({String title, String category})>(
      context: context,
      builder: (_) => _KitItemDialog(existing: existing),
    );
    if (result == null) return;

    setState(() {
      if (existing == null) {
        final id = 'custom_${DateTime.now().microsecondsSinceEpoch}';
        _items = [
          ChecklistItem(id: id, title: result.title, category: result.category),
          ..._items,
        ];
      } else {
        _items = _items
            .map(
              (item) => item.id == existing.id
                  ? item.copyWith(title: result.title, category: result.category)
                  : item,
            )
            .toList();
      }
    });
    await _saveItems();
  }

  Future<void> _confirmDelete(ChecklistItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Delete Item?',
            style: TextStyle(
              color: AppTheme.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text('Remove "${item.title}" from your emergency kit checklist?'),
          actions: [
            TextButton(
              key: const ValueKey('delete_cancel_button'),
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(foregroundColor: AppTheme.textMuted),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const ValueKey('delete_confirm_button'),
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: AppTheme.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    setState(() {
      _items = _items.where((entry) => entry.id != item.id).toList();
    });
    await _saveItems();
  }

  @override
  Widget build(BuildContext context) {
    final packedCount = _items.where((item) => item.isPacked).length;
    final totalCount = _items.length;
    final progress = totalCount == 0 ? 0.0 : packedCount / totalCount;

    final visibleItems = _items.where((item) {
      if (_filter == 'Packed') return item.isPacked;
      if (_filter == 'Needed') return !item.isPacked;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.surfaceTint,
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        foregroundColor: AppTheme.navy,
        elevation: 0,
        title: const Text(
          'Emergency Checklist',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add_kit_item_fab'),
        onPressed: () => _showItemDialog(),
        backgroundColor: AppTheme.teal,
        foregroundColor: AppTheme.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 88),
            children: [
              _ChecklistProgressCard(
                packedCount: packedCount,
                totalCount: totalCount,
                progress: progress,
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['All', 'Packed', 'Needed'].map((label) {
                  final selected = _filter == label;
                  return ChoiceChip(
                    key: ValueKey('checklist_filter_${label.toLowerCase()}'),
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) => setState(() => _filter = label),
                    selectedColor: AppTheme.teal.withValues(alpha: 0.16),
                    backgroundColor: AppTheme.white,
                    labelStyle: TextStyle(
                      color: selected ? AppTheme.navy : AppTheme.textMuted,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: selected ? AppTheme.teal : AppTheme.border,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              if (visibleItems.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: const Text(
                    'No supplies match this filter.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textMuted),
                  ),
                )
              else
                ...visibleItems.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ChecklistTile(
                      item: item,
                      onChanged: (value) => _toggleItem(item.id, value ?? false),
                      onEdit: () => _showItemDialog(existing: item),
                      onDelete: () => _confirmDelete(item),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChecklistProgressCard extends StatelessWidget {
  const _ChecklistProgressCard({
    required this.packedCount,
    required this.totalCount,
    required this.progress,
  });

  final int packedCount;
  final int totalCount;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.navy, AppTheme.navyLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PACKED STATUS',
                      style: TextStyle(
                        color: AppTheme.tealBright,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$packedCount of $totalCount supplies packed',
                      style: const TextStyle(
                        color: AppTheme.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$percent%',
                style: const TextStyle(
                  color: AppTheme.tealBright,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppTheme.white.withValues(alpha: 0.16),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.tealBright),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  const _ChecklistTile({
    required this.item,
    required this.onChanged,
    required this.onEdit,
    required this.onDelete,
  });

  final ChecklistItem item;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: item.isPacked
              ? AppTheme.teal.withValues(alpha: 0.45)
              : AppTheme.border,
        ),
      ),
      child: CheckboxListTile(
        key: ValueKey('checklist_item_${item.id}'),
        value: item.isPacked,
        onChanged: onChanged,
        activeColor: AppTheme.teal,
        checkColor: AppTheme.white,
        controlAffinity: ListTileControlAffinity.leading,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          item.title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: item.isPacked ? AppTheme.textMuted : AppTheme.navy,
            decoration: item.isPacked ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Row(
          children: [
            Text(
              item.category,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: item.isPacked
                    ? AppTheme.teal.withValues(alpha: 0.12)
                    : AppTheme.surfaceTint,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                item.isPacked ? 'Packed' : 'Needed',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: item.isPacked ? AppTheme.teal : AppTheme.textMuted,
                ),
              ),
            ),
          ],
        ),
        secondary: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: ValueKey('edit_item_${item.id}'),
              onPressed: onEdit,
              tooltip: 'Edit item',
              icon: const Icon(Icons.edit_outlined, size: 19, color: AppTheme.navy),
            ),
            IconButton(
              key: ValueKey('delete_item_${item.id}'),
              onPressed: onDelete,
              tooltip: 'Delete item',
              icon: const Icon(Icons.delete_outline, size: 19, color: Color(0xFFDC2626)),
            ),
          ],
        ),
      ),
    );
  }
}

class _KitItemDialog extends StatefulWidget {
  const _KitItemDialog({this.existing});

  final ChecklistItem? existing;

  @override
  State<_KitItemDialog> createState() => _KitItemDialogState();
}

class _KitItemDialogState extends State<_KitItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late String _selectedCategory;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existing?.title ?? '');
    _selectedCategory = widget.existing?.category ?? ChecklistItem.categories.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop((
      title: _titleController.text.trim(),
      category: _selectedCategory,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.existing == null;
    return AlertDialog(
      backgroundColor: AppTheme.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Text(
        isNew ? 'Add Kit Item' : 'Edit Kit Item',
        style: const TextStyle(
          color: AppTheme.navy,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const ValueKey('kit_item_title_field'),
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Item name',
                hintText: 'e.g. Flashlight',
              ),
              validator: (value) {
                if ((value?.trim() ?? '').isEmpty) {
                  return 'Please enter an item name';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              key: const ValueKey('kit_item_category_field'),
              initialValue: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Category'),
              items: ChecklistItem.categories
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(foregroundColor: AppTheme.textMuted),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('kit_item_save_button'),
          onPressed: _save,
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.teal,
            foregroundColor: AppTheme.white,
          ),
          child: Text(isNew ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}
