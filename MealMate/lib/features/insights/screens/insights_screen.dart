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
        return RefreshIndicator(
          onRefresh: () async {
            setState(() => _statsFuture = _loadStats());
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'Meals Logged',
                      value: '${stats.totalMeals}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      label: 'Restaurants',
                      value: '${stats.totalRestaurants}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'Total Spend',
                      value: '\$${stats.totalSpend.toStringAsFixed(2)}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      label: 'Avg Rating',
                      value: stats.avgRating != null
                          ? '${stats.avgRating!.toStringAsFixed(1)} ★'
                          : '-',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Top Cuisines', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (stats.topCuisines.isEmpty)
                const Text('No cuisine data yet.')
              else
                ...stats.topCuisines.map(
                  (c) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(c.cuisine),
                    trailing: Text(
                      '${c.visits} visits · ${c.avgRating.toStringAsFixed(1)} ★',
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text('Top Dishes', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (stats.topDishes.isEmpty)
                const Text('No dishes logged yet.')
              else
                ...stats.topDishes.map(
                  (d) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(d.dishName),
                    subtitle: Text(d.restaurantName),
                    trailing: Text('${d.rating.toStringAsFixed(1)} ★'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
