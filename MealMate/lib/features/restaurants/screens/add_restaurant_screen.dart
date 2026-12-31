import 'package:flutter/material.dart';

import '../state/restaurant_controller.dart';

class AddRestaurantScreen extends StatefulWidget {
  const AddRestaurantScreen({
    super.key,
    required this.restaurantController,
  });

  final RestaurantController restaurantController;

  @override
  State<AddRestaurantScreen> createState() => _AddRestaurantScreenState();
}

class _AddRestaurantScreenState extends State<AddRestaurantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cuisineController = TextEditingController();
  final _addressController = TextEditingController();

  int _priceTier = 2;
  bool _isWishlist = false;
  bool _submitting = false;

  static const _popularCuisines = [
    'Italian',
    'Ramen',
    'Mexican',
    'Indian',
    'Burgers',
    'Cafe',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _cuisineController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    final created = await widget.restaurantController.createRestaurant(
      name: _nameController.text,
      cuisine: _cuisineController.text,
      address: _addressController.text,
      priceTier: _priceTier,
      isWishlist: _isWishlist,
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (created != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "${created.name}"')),
      );
      Navigator.pop(context, created);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.restaurantController.error ?? 'Failed to save restaurant',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Add Restaurant')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Restaurant Name',
                    hintText: 'e.g. Noodle House',
                    prefixIcon: Icon(Icons.storefront_rounded),
                  ),
                  validator: (v) {
                    final trimmed = v?.trim() ?? '';
                    if (trimmed.isEmpty) return 'Enter a restaurant name';
                    if (trimmed.length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _cuisineController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Cuisine',
                    hintText: 'e.g. Ramen, Italian, Mexican',
                    prefixIcon: Icon(Icons.restaurant_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _popularCuisines
                      .map(
                        (c) => ActionChip(
                          label: Text(c),
                          onPressed: () =>
                              setState(() => _cuisineController.text = c),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Address / Neighborhood (optional)',
                    hintText: 'e.g. 123 Market St',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Price Tier', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 1, label: Text('\$')),
                    ButtonSegment(value: 2, label: Text('\$\$')),
                    ButtonSegment(value: 3, label: Text('\$\$\$')),
                    ButtonSegment(value: 4, label: Text('\$\$\$\$')),
                  ],
                  selected: {_priceTier},
                  onSelectionChanged: (selection) {
                    setState(() => _priceTier = selection.first);
                  },
                ),
                const SizedBox(height: 16),
                Card(
                  child: SwitchListTile(
                    title: const Text('Save to Wishlist'),
                    subtitle: const Text('Mark as a place you want to try'),
                    value: _isWishlist,
                    onChanged: (v) => setState(() => _isWishlist = v),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _submitting ? null : _submit,
                  icon: _submitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(_submitting ? 'Saving...' : 'Save Restaurant'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
