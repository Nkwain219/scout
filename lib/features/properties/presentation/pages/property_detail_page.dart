import 'package:flutter/material.dart';
import '../../../../core/di/injection_container.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../properties/domain/entities/property.dart';
import '../../../properties/domain/repositories/property_repository.dart';
import '../../../properties/data/repositories/property_repository_impl.dart';

class PropertyDetailPage extends StatefulWidget {
  final String propertyId;
  final VoidCallback onBookTap;
  final VoidCallback onBackTap;
  final Function(bool) onFavoriteTap;
  final bool isFavorite;

  const PropertyDetailPage({
    super.key,
    required this.propertyId,
    required this.onBookTap,
    required this.onBackTap,
    required this.onFavoriteTap,
    this.isFavorite = false,
  });

  @override
  State<PropertyDetailPage> createState() => _PropertyDetailPageState();
}

class _PropertyDetailPageState extends State<PropertyDetailPage> {
  final PropertyRepository _repo = sl<PropertyRepository>();
  PropertyEntity? _property;
  List<PropertyEntity> _similar = [];
  bool _isLoading = true;
  bool _isFavorite = false;
  bool _showFullDescription = false;
  int _currentImageIndex = 0;
  final PageController _imageController = PageController();

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
    _loadProperty();
  }

  @override
  void dispose() {
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _loadProperty() async {
    final result = await _repo.getPropertyById(widget.propertyId);
    result.fold(
      (failure) => setState(() => _isLoading = false),
      (property) async {
        final similarResult = await _repo.getSimilarProperties(property.id, property.propertyType);
        if (mounted) {
          setState(() {
            _property = property;
            _similar = similarResult.fold((_) => [], (p) => p);
            _isLoading = false;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoading
          ? const PropertyDetailShimmer()
          : _property == null
              ? ErrorStateWidget(onRetry: _loadProperty)
              : _buildContent(),
      bottomNavigationBar: _property == null
          ? null
          : _buildBottomBar(),
    );
  }

  Widget _buildContent() {
    final p = _property!;
    return CustomScrollView(
      slivers: [
        // Image gallery app bar
        SliverAppBar(
          expandedHeight: 320,
          pinned: true,
          backgroundColor: AppColors.background,
          leading: GestureDetector(
            onTap: widget.onBackTap,
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8)],
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.textPrimary),
            ),
          ),
          actions: [
            GestureDetector(
              onTap: () {
                setState(() => _isFavorite = !_isFavorite);
                widget.onFavoriteTap(_isFavorite);
              },
              child: Container(
                margin: const EdgeInsets.all(8),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8)],
                ),
                child: Icon(
                  _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: _isFavorite ? Colors.red : AppColors.textPrimary,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              children: [
                // Image pager
                PageView.builder(
                  controller: _imageController,
                  onPageChanged: (i) => setState(() => _currentImageIndex = i),
                  itemCount: p.images.length,
                  itemBuilder: (context, index) => CachedNetworkImage(
                    imageUrl: p.images[index],
                    fit: BoxFit.cover,
                    width: double.infinity,
                    placeholder: (_, __) => const ShimmerWidget(width: double.infinity, height: 320),
                    errorWidget: (_, __, ___) => Container(
                      color: AppColors.backgroundSecondary,
                      child: const Icon(Icons.image_not_supported_outlined, size: 48, color: AppColors.textTertiary),
                    ),
                  ),
                ),
                // Image counter
                Positioned(
                  bottom: AppSpacing.md,
                  right: AppSpacing.md,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                    child: Text(
                      '${_currentImageIndex + 1}/${p.images.length}',
                      style: AppTextStyles.bodySmall.copyWith(color: Colors.white),
                    ),
                  ),
                ),
                // Page dots
                Positioned(
                  bottom: AppSpacing.md,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      p.images.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _currentImageIndex ? 20 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == _currentImageIndex ? Colors.white : Colors.white.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Content
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Price & type
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.isForRent
                                ? AppFormatters.formatRentPrice(p.price)
                                : AppFormatters.formatPrice(p.price),
                            style: AppTextStyles.priceLarge.copyWith(color: AppColors.primaryDark),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(p.title, style: AppTextStyles.headingMedium),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 6),
                      decoration: BoxDecoration(
                        color: p.isForRent ? AppColors.accentTeal.withValues(alpha: 0.1) : AppColors.primaryDark.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                      child: Text(
                        p.isForRent ? 'For Rent' : 'For Sale',
                        style: AppTextStyles.caption.copyWith(
                          color: p.isForRent ? AppColors.accentTeal : AppColors.primaryDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.sm),

                // Location
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, size: 16, color: AppColors.accentGold),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        p.address.fullAddress,
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.lg),

                // Stats grid
                Row(
                  children: [
                    Expanded(child: _StatCard(icon: Icons.bed_rounded, value: '${p.bedrooms}', label: 'Bedrooms')),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _StatCard(icon: Icons.bathtub_rounded, value: '${p.bathrooms}', label: 'Bathrooms')),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _StatCard(icon: Icons.square_foot_rounded, value: AppFormatters.formatNumber(p.sqft), label: 'Sq Ft')),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _StatCard(icon: Icons.home_work_rounded, value: p.propertyTypeLabel, label: 'Type')),
                  ],
                ),

                const SizedBox(height: AppSpacing.xl),

                // Description
                Text('About this Property', style: AppTextStyles.headingSmall),
                const SizedBox(height: AppSpacing.sm),
                AnimatedCrossFade(
                  firstChild: Text(
                    p.description,
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.6),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  secondChild: Text(
                    p.description,
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.6),
                  ),
                  crossFadeState: _showFullDescription ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 300),
                ),
                TextButton(
                  onPressed: () => setState(() => _showFullDescription = !_showFullDescription),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                  child: Text(
                    _showFullDescription ? 'Read less' : 'Read more',
                    style: AppTextStyles.buttonSmall.copyWith(color: AppColors.accentTeal),
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Amenities
                if (p.amenities.isNotEmpty) ...[
                  Text('Amenities', style: AppTextStyles.headingSmall),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: p.amenities.map((a) => _AmenityChip(label: a)).toList(),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],

                // Agent card
                Text('Listed by', style: AppTextStyles.headingSmall),
                const SizedBox(height: AppSpacing.md),
                _AgentCard(
                  name: p.agentName,
                  rating: p.agentRating ?? 4.5,
                  avatar: p.agentAvatar,
                ),

                const SizedBox(height: AppSpacing.xl),

                // Similar properties
                if (_similar.isNotEmpty) ...[
                  Text('Similar Properties', style: AppTextStyles.headingSmall),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _similar.length,
                      itemBuilder: (context, index) {
                        final sim = _similar[index];
                        return GestureDetector(
                          onTap: () {},
                          child: Container(
                            width: 200,
                            margin: const EdgeInsets.only(right: AppSpacing.md),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppRadius.card),
                              border: Border.all(color: AppColors.border, width: 0.5),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.card),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CachedNetworkImage(
                                    imageUrl: sim.primaryImage,
                                    height: 120,
                                    width: 200,
                                    fit: BoxFit.cover,
                                    placeholder: (_, __) => const ShimmerWidget(width: 200, height: 120),
                                    errorWidget: (_, __, ___) => Container(height: 120, color: AppColors.backgroundSecondary),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(AppSpacing.sm),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          sim.isForRent ? AppFormatters.formatRentPrice(sim.price) : AppFormatters.formatPriceCompact(sim.price),
                                          style: AppTextStyles.headingSmall.copyWith(fontSize: 15, color: AppColors.primaryDark),
                                        ),
                                        Text(
                                          sim.title,
                                          style: AppTextStyles.bodySmall,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],

                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    final p = _property!;
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Price', style: AppTextStyles.caption),
              Text(
                p.isForRent ? AppFormatters.formatRentPrice(p.price) : AppFormatters.formatPrice(p.price),
                style: AppTextStyles.priceTag.copyWith(color: AppColors.primaryDark),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: PrimaryButton(
              label: 'Book a Viewing',
              onPressed: widget.onBookTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatCard({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primaryDark, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.headingSmall.copyWith(fontSize: 14),
            textAlign: TextAlign.center,
          ),
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _AmenityChip extends StatelessWidget {
  final String label;

  const _AmenityChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.accentTeal),
          const SizedBox(width: 4),
          Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _AgentCard extends StatelessWidget {
  final String name;
  final double rating;
  final String? avatar;

  const _AgentCard({required this.name, required this.rating, this.avatar});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.primaryDark,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'A',
              style: AppTextStyles.headingSmall.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.headingSmall.copyWith(fontSize: 16)),
                const SizedBox(height: 2),
                Text('Licensed Real Estate Agent', style: AppTextStyles.bodySmall),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.accentGold, size: 14),
                    const SizedBox(width: 2),
                    Text(rating.toStringAsFixed(1), style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                child: const Icon(Icons.phone_rounded, color: Colors.white, size: 18),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.backgroundTertiary,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(Icons.message_rounded, color: AppColors.primaryDark, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
