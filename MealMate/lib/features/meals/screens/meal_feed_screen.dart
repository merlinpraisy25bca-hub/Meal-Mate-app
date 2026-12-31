import 'package:flutter/material.dart';

import '../models/meal_model.dart';
import '../state/meal_controller.dart';

class MealFeedScreen extends StatefulWidget {
  const MealFeedScreen({super.key, required this.mealController});

  final MealController mealController;

  @override
  State<MealFeedScreen> createState() => _MealFeedScreenState();
}

class _MealFeedScreenState extends State<MealFeedScreen> {
  final _searchController = TextEditingController();
  String? _selectedMealType;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    widget.mealController.fetchMeals(
      query: _searchController.text,
      mealType: _selectedMealType,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search restaurants, dishes, or notes...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _applyFilters();
                      },
                    )
                  : null,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onSubmitted: (_) => _applyFilters(),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final type in [null, 'Breakfast', 'Lunch', 'Dinner', 'Snack'])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type ?? 'All'),
                    selected: _selectedMealType == type,
                    onSelected: (_) {
                      setState(() => _selectedMealType = type);
                      _applyFilters();
                    },
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: widget.mealController,
            builder: (context, _) {
              final ctrl = widget.mealController;
              if (ctrl.isLoading && ctrl.meals.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (ctrl.error != null && ctrl.meals.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(ctrl.error!),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: _applyFilters,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }
              if (ctrl.meals.isEmpty) {
                return const Center(
                  child: Text('No meals logged yet. Tap + to add your first meal!'),
                );
              }
              return RefreshIndicator(
                onRefresh: () async => _applyFilters(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: ctrl.meals.length,
                  itemBuilder: (context, index) {
                    final meal = ctrl.meals[index];
                    return _MealCard(
                      meal: meal,
                      theme: theme,
                      onDelete: () => ctrl.deleteMeal(meal.id),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({
    required this.meal,
    required this.theme,
    required this.onDelete,
  });

  final MealLogModel meal;
  final ThemeData theme;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final date = '${meal.visitedAt.year}-${meal.visitedAt.month.toString().padLeft(2, '0')}-${meal.visitedAt.day.toString().padLeft(2, '0')}';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    meal.restaurantName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Chip(
                  label: Text('${meal.overallRating.toStringAsFixed(1)} ★'),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: onDelete,
                  tooltip: 'Delete meal',
                ),
              ],
            ),
            Text(
              '${meal.mealType} · ${meal.restaurantCuisine} · $date'
              '${meal.totalCost != null ? ' · \$${meal.totalCost!.toStringAsFixed(2)}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (meal.dishes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: meal.dishes
                    .map(
                      (d) => Chip(
                        label: Text('${d.name} (${d.rating.toStringAsFixed(1)}★)'),
                        visualDensity: VisualDensity.compact,
                      ),
                    )
                    .toList(),
              ),
            ],
            if (meal.notes != null && meal.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(meal.notes!),
            ],
            if (meal.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: meal.tags
                    .map(
                      (t) => Text(
                        '#$t',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
