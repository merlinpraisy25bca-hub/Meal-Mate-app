import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../models/stats_model.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key, required this.apiClient});

  final ApiClient apiClient;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  late Future<StatsSummaryModel> _statsFuture;

  @override
  void initState() {
    super.initState();
    _statsFuture = _loadStats();
  }

  Future<StatsSummaryModel> _loadStats() async {
    final data =
        await widget.apiClient.get('/stats/summary') as Map<String, dynamic>;
    return StatsSummaryModel.fromJson(data);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<StatsSummaryModel>(
      future: _statsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Failed to load insights: ${snapshot.error}'),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () => setState(() => _statsFuture = _loadStats()),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        final stats = snapshot.data!;
        final maxVisits = stats.topCuisines.isEmpty
            ? 1
            : stats.topCuisines
                .map((e) => e.visits)
                .reduce((a, b) => a > b ? a : b);

        return RefreshIndicator(
          onRefresh: () async {
            setState(() => _statsFuture = _loadStats());
          },
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 640 ? 4 : 2;
                      return GridView.count(
                        crossAxisCount: cols,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: cols == 4 ? 1.5 : 1.7,
                        children: [
                          _StatTile(
                            label: 'Meals Logged',
                            value: '${stats.totalMeals}',
                            icon: Icons.restaurant_rounded,
                          ),
                          _StatTile(
                            label: 'Restaurants',
                            value: '${stats.totalRestaurants}',
                            icon: Icons.storefront_rounded,
                          ),
                          _StatTile(
                            label: 'Total Spend',
                            value: '\$${stats.totalSpend.toStringAsFixed(2)}',
                            icon: Icons.payments_outlined,
                          ),
                          _StatTile(
                            label: 'Avg Rating',
                            value: stats.avgRating != null
                                ? '${stats.avgRating!.toStringAsFixed(1)} ★'
                                : '-',
                            icon: Icons.star_rounded,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Top Cuisines',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (stats.topCuisines.isEmpty)
                            const Text('No cuisine data yet.')
                          else
                            ...stats.topCuisines.map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          c.cuisine,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          '${c.visits} visits · ${c.avgRating.toStringAsFixed(1)} ★',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    LinearProgressIndicator(
                                      value: c.visits / maxVisits,
                                      borderRadius: BorderRadius.circular(6),
                                      minHeight: 7,
                                    ),
                                  ],
                                ),
                              ),
                            ),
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
                          Text(
                            'Top Rated Dishes',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (stats.topDishes.isEmpty)
                            const Text('No dishes logged yet.')
                          else
                            ...stats.topDishes.map(
                              (d) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  backgroundColor:
                                      theme.colorScheme.secondaryContainer,
                                  child: const Icon(Icons.star_rounded),
                                ),
                                title: Text(
                                  d.dishName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(d.restaurantName),
                                trailing: Text(
                                  '${d.rating.toStringAsFixed(1)} ★',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
