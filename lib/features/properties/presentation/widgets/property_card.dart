import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../domain/entities/property.dart';

/// Large featured property card for horizontal carousel
class FeaturedPropertyCard extends StatefulWidget {
  final PropertyEntity property;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final bool isFavorite;

  const FeaturedPropertyCard({
    super.key,
    required this.property,
    required this.onTap,
    required this.onFavoriteTap,
    this.isFavorite = false,
  });

  @override
  State<FeaturedPropertyCard> createState() => _FeaturedPropertyCardState();
}

class _FeaturedPropertyCardState extends State<FeaturedPropertyCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: 280,
          margin: const EdgeInsets.only(right: AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.large),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.large),
            child: Stack(
              children: [
                // Image
                CachedNetworkImage(
                  imageUrl: widget.property.primaryImage,
                  width: 280,
                  height: 220,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => const ShimmerWidget(width: 280, height: 220),
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.backgroundSecondary,
                    child: const Icon(Icons.image_not_supported_outlined, color: AppColors.textTertiary),
                  ),
                ),

                // Gradient overlay
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0xCC000000)],
                        stops: [0.4, 1.0],
                      ),
                    ),
                  ),
                ),

                // Price badge (top left)
                Positioned(
                  top: AppSpacing.md,
                  left: AppSpacing.md,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentGold,
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                    child: Text(
                      widget.property.isForRent
                          ? AppFormatters.formatRentPrice(widget.property.price)
                          : AppFormatters.formatPriceCompact(widget.property.price),
                      style: AppTextStyles.buttonSmall.copyWith(color: Colors.white),
                    ),
                  ),
                ),

                // Listing type badge
                Positioned(
                  top: AppSpacing.md,
                  right: AppSpacing.md + 40,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: widget.property.isForRent ? AppColors.accentTeal : AppColors.primaryDark,
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                    child: Text(
                      widget.property.isForRent ? 'For Rent' : 'For Sale',
                      style: AppTextStyles.bodySmall.copyWith(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),

                // Favorite button (top right)
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: GestureDetector(
                    onTap: widget.onFavoriteTap,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        widget.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: widget.isFavorite ? Colors.red : Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),

                // Bottom info
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.property.title,
                          style: AppTextStyles.headingSmall.copyWith(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded, color: AppColors.accentGold, size: 12),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                widget.property.address.shortAddress,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            _SpecItem(
                              icon: Icons.bed_rounded,
                              value: '${widget.property.bedrooms}',
                              label: 'bed',
                            ),
                            const SizedBox(width: AppSpacing.md),
                            _SpecItem(
                              icon: Icons.bathtub_rounded,
                              value: '${widget.property.bathrooms}',
                              label: 'bath',
                            ),
                            const SizedBox(width: AppSpacing.md),
                            _SpecItem(
                              icon: Icons.square_foot_rounded,
                              value: AppFormatters.formatNumber(widget.property.sqft),
                              label: 'sqft',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpecItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _SpecItem({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.7), size: 12),
        const SizedBox(width: 3),
        Text(
          '$value $label',
          style: AppTextStyles.bodySmall.copyWith(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

/// Standard property card for list view
class PropertyCard extends StatefulWidget {
  final PropertyEntity property;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final bool isFavorite;

  const PropertyCard({
    super.key,
    required this.property,
    required this.onTap,
    required this.onFavoriteTap,
    this.isFavorite = false,
  });

  @override
  State<PropertyCard> createState() => _PropertyCardState();
}

class _PropertyCardState extends State<PropertyCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.border, width: 0.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
                child: Stack(
                  children: [
                    CachedNetworkImage(
                      imageUrl: widget.property.primaryImage,
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => const ShimmerWidget(width: double.infinity, height: 200),
                      errorWidget: (_, __, ___) => Container(
                        height: 200,
                        color: AppColors.backgroundSecondary,
                        child: const Icon(Icons.image_not_supported_outlined, color: AppColors.textTertiary, size: 40),
                      ),
                    ),
                    // Listing type badge
                    Positioned(
                      top: AppSpacing.sm,
                      left: AppSpacing.sm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
                        decoration: BoxDecoration(
                          color: widget.property.isForRent ? AppColors.accentTeal : AppColors.primaryDark,
                          borderRadius: BorderRadius.circular(AppRadius.chip),
                        ),
                        child: Text(
                          widget.property.isForRent ? 'For Rent' : 'For Sale',
                          style: AppTextStyles.bodySmall.copyWith(color: Colors.white, fontSize: 11),
                        ),
                      ),
                    ),
                    // Favorite button
                    Positioned(
                      top: AppSpacing.sm,
                      right: AppSpacing.sm,
                      child: GestureDetector(
                        onTap: widget.onFavoriteTap,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: Icon(
                            widget.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: widget.isFavorite ? Colors.red : AppColors.textTertiary,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Info
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Price
                    Text(
                      widget.property.isForRent
                          ? AppFormatters.formatRentPrice(widget.property.price)
                          : AppFormatters.formatPrice(widget.property.price),
                      style: AppTextStyles.priceTag.copyWith(color: AppColors.primaryDark),
                    ),
                    const SizedBox(height: AppSpacing.xs),

                    // Title
                    Text(
                      widget.property.title,
                      style: AppTextStyles.headingSmall.copyWith(fontSize: 16),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),

                    // Location
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textTertiary),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            widget.property.address.fullAddress,
                            style: AppTextStyles.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.md),
                    const Divider(height: 1, color: AppColors.divider),
                    const SizedBox(height: AppSpacing.md),

                    // Specs
                    Row(
                      children: [
                        _CardSpec(
                          icon: Icons.bed_rounded,
                          value: '${widget.property.bedrooms} bed',
                        ),
                        const SizedBox(width: AppSpacing.md),
                        _CardSpec(
                          icon: Icons.bathtub_rounded,
                          value: '${widget.property.bathrooms} bath',
                        ),
                        const SizedBox(width: AppSpacing.md),
                        _CardSpec(
                          icon: Icons.square_foot_rounded,
                          value: '${AppFormatters.formatNumber(widget.property.sqft)} sqft',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardSpec extends StatelessWidget {
  final IconData icon;
  final String value;

  const _CardSpec({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(value, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}
