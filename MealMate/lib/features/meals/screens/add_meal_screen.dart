import 'package:flutter/material.dart';

import '../../../shared/widgets/star_rating_bar.dart';
import '../../restaurants/models/restaurant_model.dart';
import '../../restaurants/state/restaurant_controller.dart';
import '../models/meal_model.dart';
import '../state/meal_controller.dart';

class AddMealScreen extends StatefulWidget {
  const AddMealScreen({
    super.key,
    required this.mealController,
    required this.restaurantController,
    this.existingMeal,
  });

  final MealController mealController;
  final RestaurantController restaurantController;
  final MealLogModel? existingMeal;

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final _formKey = GlobalKey<FormState>();
  final _costController = TextEditingController();
  final _notesController = TextEditingController();
  final _tagsController = TextEditingController();
  final _dishNameController = TextEditingController();

  int? _selectedRestaurantId;
  String _mealType = 'Dinner';
  DateTime _visitedAt = DateTime.now();
  double _overallRating = 4.0;
  final List<DishModel> _dishes = [];
  bool _submitting = false;

  bool get _isEditing => widget.existingMeal != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingMeal;
    if (existing != null) {
      _selectedRestaurantId = existing.restaurantId;
      _mealType = existing.mealType;
      _visitedAt = existing.visitedAt.toLocal();
      _overallRating = existing.overallRating;
      if (existing.totalCost != null) {
        _costController.text = existing.totalCost!.toStringAsFixed(2);
      }
      _notesController.text = existing.notes ?? '';
      _tagsController.text = existing.tags.join(', ');
      _dishes.addAll(existing.dishes);
    } else {
      final list = widget.restaurantController.restaurants;
      if (list.isNotEmpty) {
        _selectedRestaurantId = list.first.id;
      }
    }
  }

  @override
  void dispose() {
    _costController.dispose();
    _notesController.dispose();
    _tagsController.dispose();
    _dishNameController.dispose();
    super.dispose();
  }

  Future<void> _quickAddRestaurant() async {
    final nameCtrl = TextEditingController();
    final cuisineCtrl = TextEditingController(text: 'General');
    final created = await showDialog<RestaurantModel>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Restaurant'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Restaurant Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: cuisineCtrl,
              decoration: const InputDecoration(labelText: 'Cuisine'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              final res = await widget.restaurantController.createRestaurant(
                name: nameCtrl.text,
                cuisine: cuisineCtrl.text,
              );
              if (ctx.mounted) Navigator.pop(ctx, res);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (created != null) {
      setState(() => _selectedRestaurantId = created.id);
    }
    nameCtrl.dispose();
    cuisineCtrl.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitedAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() {
        _visitedAt = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _visitedAt.hour,
          _visitedAt.minute,
        );
      });
    }
  }

  void _addDish() {
    final name = _dishNameController.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _dishes.add(DishModel(name: name, rating: _overallRating));
      _dishNameController.clear();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedRestaurantId == null) {
      return;
    }
    setState(() => _submitting = true);
    final tags = _tagsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final cost = double.tryParse(_costController.text.trim());

    if (_isEditing) {
      final updated = await widget.mealController.updateMeal(
        mealId: widget.existingMeal!.id,
        restaurantId: _selectedRestaurantId!,
        mealType: _mealType,
        overallRating: _overallRating,
        visitedAt: _visitedAt,
        totalCost: cost,
        notes: _notesController.text,
        dishes: _dishes,
        tags: tags,
      );
      if (!mounted) return;
      setState(() => _submitting = false);
      if (updated != null) {
        Navigator.pop(context, updated);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.mealController.error ?? 'Failed to update meal'),
          ),
        );
      }
      return;
    }

    final ok = await widget.mealController.createMeal(
      restaurantId: _selectedRestaurantId!,
      mealType: _mealType,
      overallRating: _overallRating,
      visitedAt: _visitedAt,
      totalCost: cost,
      notes: _notesController.text,
      dishes: _dishes,
      tags: tags,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.mealController.error ?? 'Failed to save meal'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Meal' : 'Log a Meal')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ListenableBuilder(
                  listenable: widget.restaurantController,
                  builder: (context, _) {
                    final items = widget.restaurantController.restaurants;
                    final validIds = items.map((r) => r.id).toSet();
                    final safeRestaurantId = validIds.contains(_selectedRestaurantId)
                        ? _selectedRestaurantId
                        : null;
                    return Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            key: ValueKey(safeRestaurantId),
                            initialValue: safeRestaurantId,
                            decoration: const InputDecoration(
                              labelText: 'Restaurant',
                            ),
                            items: items
                                .map(
                                  (r) => DropdownMenuItem(
                                    value: r.id,
                                    child: Text('${r.name} (${r.cuisine})'),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedRestaurantId = v),
                            validator: (v) => v == null
                                ? 'Select or add a restaurant'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          onPressed: _quickAddRestaurant,
                          icon: const Icon(Icons.add_business_rounded),
                          tooltip: 'Add Restaurant',
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Meal Type',
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: const [
                    'Breakfast',
                    'Lunch',
                    'Dinner',
                    'Snack',
                    'Dessert',
                  ]
                      .map(
                        (t) => ChoiceChip(
                          label: Text(t),
                          selected: _mealType == t,
                          onSelected: (_) => setState(() => _mealType = t),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date Visited',
                      prefixIcon: Icon(Icons.calendar_today_rounded),
                    ),
                    child: Text(
                      '${_visitedAt.year}-${_visitedAt.month.toString().padLeft(2, '0')}-${_visitedAt.day.toString().padLeft(2, '0')}',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Text(
                          'Rating',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        StarRatingBar(
                          rating: _overallRating,
                          size: 30,
                          onChanged: (v) => setState(() => _overallRating = v),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _overallRating.toStringAsFixed(1),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _costController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Total Cost (optional)',
                    prefixText: '\$ ',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final parsed = double.tryParse(v.trim());
                    if (parsed == null || parsed < 0) {
                      return 'Enter a valid non-negative amount';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _dishNameController,
                        onSubmitted: (_) => _addDish(),
                        decoration: const InputDecoration(
                          labelText: 'Food / Dish Name',
                          hintText: 'e.g. Tonkotsu Ramen',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      onPressed: _addDish,
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                if (_dishes.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _dishes
                        .asMap()
                        .entries
                        .map(
                          (entry) => InputChip(
                            label: Text(entry.value.name),
                            onDeleted: () =>
                                setState(() => _dishes.removeAt(entry.key)),
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 14),
                TextFormField(
                  controller: _tagsController,
                  decoration: const InputDecoration(
                    labelText: 'Tags (comma-separated)',
                    hintText: 'spicy, date-night, cozy',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  maxLength: 2000,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEditing ? 'Update Meal Log' : 'Save Meal Log'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
