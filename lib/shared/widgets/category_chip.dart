import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';


class CategoryChip extends StatelessWidget {
  final String category;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool showCount;

  const CategoryChip({
    super.key,
    required this.category,
    this.isSelected = false,
    this.onTap,
    this.showCount = false,
  });

  IconData _getIconData(String category) {
    switch (category.toLowerCase()) {
      case 'home care':
        return Icons.elderly;
      case 'technician':
        return Icons.build;
      case 'beauticians':
        return Icons.face_retouching_natural;
      case 'plumbing':
        return Icons.plumbing;
      case 'care taker':
        return Icons.volunteer_activism;
      case 'health care':
        return Icons.health_and_safety;
      default:
        return Icons.category;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'home care':
        return AppTheme.homeCareColor;
      case 'technician':
        return AppTheme.techColor;
      case 'beauticians':
        return AppTheme.beauticiansColor;
      case 'plumbing':
        return AppTheme.plumbingColor;
      case 'care taker':
        return AppTheme.careTakerColor;
      case 'health care':
        return AppTheme.healthColor;
      default:
        return AppTheme.primaryPurple;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getCategoryColor(category);
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.largeRadius),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.largeRadius),
            border: Border.all(
              color: isSelected ? color : color.withOpacity(0.3),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getIconData(category),
                size: 20,
                color: isSelected ? Colors.white : color,
              ),
              const SizedBox(width: 8),
              Text(
                category,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : color,
                ),
              ),
              if (showCount) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? Colors.white.withOpacity(0.2) 
                        : color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${10 + (category.length * 3)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : color,
                    ),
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

// Category Grid Item
class CategoryGridItem extends StatelessWidget {
  final String category;
  final VoidCallback? onTap;
  final int? providerCount;

  const CategoryGridItem({
    super.key,
    required this.category,
    this.onTap,
    this.providerCount,
  });

  IconData _getIconData(String category) {
    switch (category.toLowerCase()) {
      case 'home care':
        return Icons.elderly;
      case 'technician':
        return Icons.build;
      case 'beauticians':
        return Icons.face_retouching_natural;
      case 'plumbing':
        return Icons.plumbing;
      case 'care taker':
        return Icons.volunteer_activism;
      case 'health care':
        return Icons.health_and_safety;
      default:
        return Icons.category;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'home care':
        return AppTheme.homeCareColor;
      case 'technician':
        return AppTheme.techColor;
      case 'beauticians':
        return AppTheme.beauticiansColor;
      case 'plumbing':
        return AppTheme.plumbingColor;
      case 'care taker':
        return AppTheme.careTakerColor;
      case 'health care':
        return AppTheme.healthColor;
      default:
        return AppTheme.primaryPurple;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getCategoryColor(category);
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.mdSpacing),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.1),
                color.withOpacity(0.05),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getIconData(category),
                  size: 30,
                  color: color,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                category,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (providerCount != null) ...[
                const SizedBox(height: 4),
                Text(
                  '$providerCount providers',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary.withOpacity(0.8),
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

// Rating Chip
class RatingChip extends StatelessWidget {
  final double rating;
  final bool isSelected;
  final VoidCallback? onTap;

  const RatingChip({
    super.key,
    required this.rating,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.smallRadius),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected 
                ? Colors.amber.withOpacity(0.2) 
                : AppTheme.backgroundWhite,
            borderRadius: BorderRadius.circular(AppTheme.smallRadius),
            border: Border.all(
              color: isSelected 
                  ? Colors.amber 
                  : AppTheme.textSecondary.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.star,
                size: 18,
                color: Colors.amber,
              ),
              const SizedBox(width: 4),
              Text(
                rating.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isSelected 
                      ? Colors.amber.shade800 
                      : AppTheme.textPrimary,
                ),
              ),
              const Text(
                '+',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

