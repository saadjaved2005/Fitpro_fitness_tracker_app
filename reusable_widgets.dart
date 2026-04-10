export 'custom_button.dart';
export 'custom_card.dart';
export 'custom_input.dart';
export 'custom_loading.dart';
export 'custom_state.dart';
export 'badge.dart';
export 'bottom_nav_bar.dart';

import 'package:flutter/material.dart';
import '../config/theme.dart';

/// Divider with custom styling
class CustomDivider extends StatelessWidget {
  final double height;
  final Color? color;

  const CustomDivider({
    Key? key,
    this.height = 1,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height,
      color: color ?? Theme.of(context).dividerColor,
      thickness: 1,
    );
  }
}

/// Section header with title
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onViewAll;

  const SectionHeader({
    Key? key,
    required this.title,
    this.subtitle,
    this.onViewAll,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            child: Text(
              'View All',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

/// Progress ring indicator
class ProgressRing extends StatelessWidget {
  final double value;
  final double size;
  final String label;
  final Color? color;

  const ProgressRing({
    Key? key,
    required this.value,
    this.size = 100,
    this.label = '',
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: value.clamp(0.0, 1.0),
              strokeWidth: 8,
              valueColor: AlwaysStoppedAnimation<Color>(
                color ?? Theme.of(context).primaryColor,
              ),
              backgroundColor: Theme.of(context).dividerColor,
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${(value * 100).toStringAsFixed(0)}%',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (label.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Horizontal scroll list
class HorizontalScrollList extends StatelessWidget {
  final List<Widget> items;
  final EdgeInsetsGeometry padding;

  const HorizontalScrollList({
    Key? key,
    required this.items,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: List.generate(
          items.length,
          (index) => Padding(
            padding: EdgeInsets.only(
              right: index < items.length - 1 ? AppSpacing.lg : 0,
            ),
            child: items[index],
          ),
        ),
      ),
    );
  }
}