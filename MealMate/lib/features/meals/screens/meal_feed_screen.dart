import 'dart:async';

import 'package:flutter/material.dart';

import '../../../shared/widgets/star_rating_bar.dart';
import '../../restaurants/state/restaurant_controller.dart';
import '../models/meal_model.dart';
import '../state/meal_controller.dart';
import 'meal_detail_screen.dart';

class MealFeedScreen extends StatefulWidget {
  const MealFeedScreen({
    super.key,
    required this.mealController,
    required this.restaurantController,
  });

  final MealController mealController;
  final RestaurantController restaurantController;

  @override
  State<MealFeedScreen> createState() => _MealFeedScreenState();
}

class _MealFeedScreenState extends State<MealFeedScreen> {
  final _searchController = TextEditingController();
  String? _selectedMealType;
  int? _selectedRestaurantId;
  double? _minRating;
  String _sortBy = 'date_desc';
  Timer? _debounce;

  static const _sortOptions = {
    'date_desc': 'Newest Date',
    'date_asc': 'Oldest Date',
    'rating_desc': 'Highest Rating',
    'rating_asc': 'Lowest Rating',
    'restaurant_asc': 'Restaurant A–Z',
    'restaurant_desc': 'Restaurant Z–A',
  };

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String _) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _applyFilters);
  }

  void _applyFilters() {
    widget.mealController.fetchMeals(
      query: _searchController.text,
      mealType: _selectedMealType,
      restaurantId: _selectedRestaurantId,
      minRating: _minRating,
      sortBy: _sortBy,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by restaurant or food name...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _debounce?.cancel();
                          _searchController.clear();
                          setState(() {});
                          _applyFilters();
                        },
                      )
                    : null,
                isDense: true,
              ),
              onChanged: _onSearchChanged,
              onSubmitted: (_) {
                _debounce?.cancel();
                _applyFilters();
              },
            ),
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
                  child: FilterChip(
                    label: Text(type ?? 'All Meals'),
                    selected: _selectedMealType == type,
                    onSelected: (_) {
                      setState(() => _selectedMealType = type);
                      _applyFilters();
                    },
                  ),
                ),
              for (final rating in [4.0, 4.5])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text('${rating.toStringAsFixed(1)}+ ★'),
                    selected: _minRating == rating,
                    onSelected: (selected) {
                      setState(() => _minRating = selected ? rating : null);
                      _applyFilters();
                    },
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Row(
              children: [
                Expanded(
                  child: ListenableBuilder(
                    listenable: widget.restaurantController,
                    builder: (context, _) {
                      final restaurants =
                          widget.restaurantController.restaurants;
                      final validIds = restaurants.map((r) => r.id).toSet();
                      final safeRestaurantId =
                          validIds.contains(_selectedRestaurantId)
                              ? _selectedRestaurantId
                              : null;
                      return DropdownButtonFormField<int?>(
                        key: ValueKey(safeRestaurantId),
                        initialValue: safeRestaurantId,
                        isDense: true,
                        decoration: const InputDecoration(
                          labelText: 'Restaurant',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('All Restaurants'),
                          ),
                          ...restaurants.map(
                            (r) => DropdownMenuItem<int?>(
                              value: r.id,
                              child: Text(
                                r.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => _selectedRestaurantId = value);
                          _applyFilters();
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _sortBy,
                    isDense: true,
                    decoration: const InputDecoration(
                      labelText: 'Sort By',
                      prefixIcon: Icon(Icons.sort_rounded, size: 18),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    items: _sortOptions.entries
                        .map(
                          (e) => DropdownMenuItem<String>(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _sortBy = value);
                      _applyFilters();
                    },
                  ),
                ),
              ],
            ),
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
                      Icon(
                        Icons.cloud_off_rounded,
                        size: 48,
                        color: theme.colorScheme.outline,
                      ),
                      const SizedBox(height: 10),
                      Text(ctrl.error!),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _applyFilters,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }
              if (ctrl.meals.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lunch_dining_outlined,
                          size: 56,
                          color: theme.colorScheme.primary.withValues(alpha: 0.6),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No meals logged yet',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap "Log Meal" to record your first restaurant visit.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () async => _applyFilters(),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final crossAxisCount = width >= 1100
                        ? 3
                        : width >= 720
                            ? 2
                            : 1;

                    if (crossAxisCount == 1) {
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                        itemCount: ctrl.meals.length,
                        itemBuilder: (context, index) => _MealCard(
                          meal: ctrl.meals[index],
                          theme: theme,
                          onTap: () => _openDetail(ctrl.meals[index]),
                          onDelete: () =>
                              _confirmAndDelete(ctrl.meals[index]),
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        mainAxisExtent: 215,
                      ),
                      itemCount: ctrl.meals.length,
                      itemBuilder: (context, index) => _MealCard(
                        meal: ctrl.meals[index],
                        theme: theme,
                        onTap: () => _openDetail(ctrl.meals[index]),
                        onDelete: () => _confirmAndDelete(ctrl.meals[index]),
                      ),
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

  Future<void> _confirmAndDelete(MealLogModel meal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Meal Log?'),
        content: Text(
          'Are you sure you want to remove your visit to ${meal.restaurantName}?',
        ),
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
    if (confirmed != true || !mounted) return;
    final ok = await widget.mealController.deleteMeal(meal.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Deleted meal at ${meal.restaurantName}'
              : (widget.mealController.error ?? 'Failed to delete meal'),
        ),
      ),
    );
  }

  void _openDetail(MealLogModel meal) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MealDetailScreen(
          meal: meal,
          mealController: widget.mealController,
          restaurantController: widget.restaurantController,
        ),
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({
    required this.meal,
    required this.theme,
    required this.onTap,
    required this.onDelete,
  });

  final MealLogModel meal;
  final ThemeData theme;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  IconData _mealIcon(String mealType) {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return Icons.free_breakfast_rounded;
      case 'lunch':
        return Icons.lunch_dining_rounded;
      case 'snack':
        return Icons.bakery_dining_rounded;
      case 'dessert':
        return Icons.icecream_rounded;
      default:
        return Icons.dinner_dining_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final date =
        '${meal.visitedAt.year}-${meal.visitedAt.month.toString().padLeft(2, '0')}-${meal.visitedAt.day.toString().padLeft(2, '0')}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primaryContainer,
                          theme.colorScheme.secondaryContainer,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      _mealIcon(meal.mealType),
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meal.restaurantName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${meal.mealType} · ${meal.restaurantCuisine} · $date',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (meal.totalCost != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '\$${meal.totalCost!.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    tooltip: 'Delete meal',
                    onPressed: onDelete,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  StarRatingBar(rating: meal.overallRating, size: 18),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      meal.overallRating.toStringAsFixed(1),
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.amber.shade900,
                      ),
                    ),
                  ),
                ],
              ),
              if (meal.dishes.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: meal.dishes
                      .take(3)
                      .map(
                        (d) => Chip(
                          avatar: Icon(
                            Icons.restaurant_rounded,
                            size: 14,
                            color: theme.colorScheme.primary,
                          ),
                          label: Text(
                            d.name,
                            style: const TextStyle(fontSize: 12),
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
              ],
              if (meal.notes != null && meal.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  meal.notes!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
