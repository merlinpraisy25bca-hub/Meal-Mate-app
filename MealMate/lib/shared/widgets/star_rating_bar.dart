import 'package:flutter/material.dart';

class StarRatingBar extends StatelessWidget {
  const StarRatingBar({
    super.key,
    required this.rating,
    this.onChanged,
    this.size = 24,
  });

  final double rating;
  final ValueChanged<double>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final activeColor = Colors.amber.shade700;
    final inactiveColor = Theme.of(context).colorScheme.outlineVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starValue = index + 1.0;
        final IconData icon;
        if (rating >= starValue) {
          icon = Icons.star_rounded;
        } else if (rating >= starValue - 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }

        final star = Icon(
          icon,
          size: size,
          color: rating >= starValue - 0.5 ? activeColor : inactiveColor,
        );

        if (onChanged == null) return star;
        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => onChanged!(starValue),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: star,
          ),
        );
      }),
    );
  }
}
