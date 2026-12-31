import 'package:flutter/material.dart';

import '../../../shared/widgets/star_rating_bar.dart';
import '../../restaurants/state/restaurant_controller.dart';
import '../models/meal_model.dart';
import '../state/meal_controller.dart';
import 'add_meal_screen.dart';

class MealDetailScreen extends StatefulWidget {
  const MealDetailScreen({
    super.key,
    required this.meal,
    required this.mealController,
    required this.restaurantController,
  });

  final MealLogModel meal;
  final MealController mealController;
  final RestaurantController restaurantController;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late MealLogModel _meal;

  @override
  void initState() {
    super.initState();
    _meal = widget.meal;
  }

  Future<void> _openEditMeal() async {
    final updated = await Navigator.of(context).push<MealLogModel>(
      MaterialPageRoute(
        builder: (_) => AddMealScreen(
          mealController: widget.mealController,
          restaurantController: widget.restaurantController,
          existingMeal: _meal,
        ),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _meal = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal updated')),
      );
    }
  }

  Future<void> _updateRating(double rating) async {
    final updated =
        await widget.mealController.updateMealRating(_meal.id, rating);
    if (!mounted) return;
    if (updated != null) {
      setState(() => _meal = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Updated rating to ${rating.toStringAsFixed(1)} ★'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.mealController.error ?? 'Failed to update rating',
          ),
        ),
      );
    }
  }

  Future<void> _editNotes() async {
    final controller = TextEditingController(text: _meal.notes ?? '');
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Personal Meal Notes'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'How was the flavor, service, or atmosphere?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save Notes'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (saved == null || !mounted) return;

    final updated = await widget.mealController.updateMealNotes(_meal.id, saved);
    if (!mounted) return;
    if (updated != null) {
      setState(() => _meal = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal notes saved')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.mealController.error ?? 'Failed to save notes'),
        ),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Meal Log?'),
        content: Text('Remove your visit to ${_meal.restaurantName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      final ok = await widget.mealController.deleteMeal(_meal.id);
      if (ok && mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date =
        '${_meal.visitedAt.year}-${_meal.visitedAt.month.toString().padLeft(2, '0')}-${_meal.visitedAt.day.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: Text(_meal.restaurantName),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit meal',
            onPressed: _openEditMeal,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete meal',
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _meal.mealType,
                              style: TextStyle(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _meal.restaurantCuisine,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            date,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          StarRatingBar(
                            rating: _meal.overallRating,
                            size: 28,
                            onChanged: _updateRating,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _meal.overallRating.toStringAsFixed(1),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          if (_meal.totalCost != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '\$${_meal.totalCost!.toStringAsFixed(2)}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (_meal.tags.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _meal.tags
                              .map(
                                (t) => Chip(
                                  label: Text('#$t'),
                                  visualDensity: VisualDensity.compact,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Personal Notes',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: _editNotes,
                            icon: const Icon(Icons.edit_note_rounded),
                            label: Text(
                              (_meal.notes == null || _meal.notes!.isEmpty)
                                  ? 'Add Note'
                                  : 'Edit',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        (_meal.notes == null || _meal.notes!.isEmpty)
                            ? 'No personal notes yet. Tap "Add Note" to jot down your thoughts.'
                            : _meal.notes!,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: (_meal.notes == null || _meal.notes!.isEmpty)
                              ? theme.colorScheme.onSurfaceVariant
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Dishes Ordered (${_meal.dishes.length})',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              if (_meal.dishes.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No individual dishes recorded for this visit.'),
                  ),
                )
              else
                ..._meal.dishes.map(
                  (d) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      title: Text(
                        d.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Row(
                        children: [
                          StarRatingBar(rating: d.rating, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            d.wouldOrderAgain ? 'Order again' : 'Skip next time',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      trailing: d.price != null
                          ? Text(
                              '\$${d.price!.toStringAsFixed(2)}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : null,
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
