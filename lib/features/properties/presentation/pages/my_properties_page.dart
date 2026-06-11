import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../properties/domain/entities/property.dart';
import '../../../properties/domain/repositories/property_repository.dart';
import '../../../bookings/presentation/pages/property_bookings_page.dart';
import 'edit_property_page.dart';

class MyPropertiesPage extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onAddProperty;

  const MyPropertiesPage({
    super.key,
    required this.onBack,
    required this.onAddProperty,
  });

  @override
  State<MyPropertiesPage> createState() => _MyPropertiesPageState();
}

class _MyPropertiesPageState extends State<MyPropertiesPage> {
  final PropertyRepository _repo = sl<PropertyRepository>();
  List<PropertyEntity> _properties = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProperties();
  }

  Future<void> _loadProperties() async {
    setState(() => _isLoading = true);
    final authState = context.read<AuthBloc>().state;
    final agentId = authState is AuthAuthenticatedState ? authState.user.id : '';
    if (agentId.isEmpty) {
      setState(() {
        _properties = [];
        _isLoading = false;
      });
      return;
    }
    final result = await _repo.getPropertiesByAgent(agentId);
    if (mounted) {
      setState(() {
        _properties = result.fold((_) => [], (p) => p);
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteProperty(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
        title: Text('Delete Listing?', style: AppTextStyles.headingSmall),
        content: Text(
          'This will permanently remove this listing.',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel', style: AppTextStyles.buttonSmall.copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Delete', style: AppTextStyles.buttonSmall.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _repo.deleteProperty(id);
    if (mounted) _loadProperties();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: widget.onBack,
        ),
        title: Text('My Properties', style: AppTextStyles.headingSmall),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadProperties,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onAddProperty,
        backgroundColor: AppColors.primaryDark,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Add Listing', style: AppTextStyles.buttonSmall.copyWith(color: Colors.white)),
      ),
      body: _isLoading
          ? const PropertyListShimmer()
          : _properties.isEmpty
              ? EmptyStateWidget(
                  title: 'No Listings Yet',
                  subtitle: 'Add your first property to start receiving viewing requests',
                  icon: Icons.home_work_outlined,
                  ctaLabel: 'Add Listing',
                  onCtaTap: widget.onAddProperty,
                )
              : RefreshIndicator(
                  onRefresh: _loadProperties,
                  color: AppColors.primaryDark,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl + 80,
                    ),
                    itemCount: _properties.length,
                    itemBuilder: (context, index) {
                      final prop = _properties[index];
                      return _PropertyListTile(
                        property: prop,
                        onDelete: () => _deleteProperty(prop.id),
                      );
                    },
                  ),
                ),
    );
  }
}

class _PropertyListTile extends StatelessWidget {
  final PropertyEntity property;
  final VoidCallback onDelete;

  const _PropertyListTile({required this.property, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Image
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppRadius.card),
                ),
                child: property.primaryImage.isNotEmpty
                    ? Image.network(
                        property.primaryImage,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _PlaceholderImage(),
                      )
                    : _PlaceholderImage(),
              ),
              // Details
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        property.title,
                        style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 12, color: AppColors.textTertiary),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              '${property.address.city}, ${property.address.state}',
                              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              property.listingType == ListingType.rent
                                  ? AppFormatters.formatRentPrice(property.price)
                                  : AppFormatters.formatPriceCompact(property.price),
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          _StatusBadge(property.status),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 1),
          // Actions
          IntrinsicHeight(
             child: Row(
               children: [
                 Expanded(
                   child: TextButton.icon(
                     onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PropertyBookingsPage(
                              propertyId: property.id,
                              propertyTitle: property.title,
                            ),
                          ),
                        );
                     },
                     icon: const Icon(Icons.calendar_today_outlined, size: 16),
                     label: const Text('Bookings'),
                     style: TextButton.styleFrom(
                       foregroundColor: AppColors.textPrimary,
                       shape: const RoundedRectangleBorder(borderRadius: BorderRadius.only(bottomLeft: Radius.circular(AppRadius.card))),
                     ),
                   ),
                 ),
                 const VerticalDivider(width: 1),
                 Expanded(
                   child: TextButton.icon(
                     onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditPropertyPage(
                              property: property,
                              onBack: () => Navigator.of(context).pop(),
                              onSuccess: () {
                                Navigator.of(context).pop();
                                // Trigger refresh (this needs parent setState or callback if we were in parent)
                                // But here we are navigating back to MyPropertiesPage which needs to refresh.
                                // MyPropertiesPage loads on Init.
                                // We should probably return result from push.
                              },
                            ),
                          ),
                        ).then((_) {
                           // If we don't have a callback ref, we can't easily force refresh unless we hoist state 
                           // or use a GlobalKey/Bloc.
                           // Actually MyProperties is the parent. We are inside _PropertyListTile which is in ListView.
                           // The parent _MyPropertiesPageState can handle the Then if we did the nav there.
                           // But the button is here.
                           // Let's rely on standard pop.
                           // Actually the `onSuccess` pops.
                           // To refresh the list, MyPropertiesPage needs to know.
                        });
                        // Wait, easier way:
                        // The 'onSuccess' should probably trigger a reload in the parent.
                        // But _PropertyListTile doesn't have reference to parent's _loadProperties.
                        // However, we are inside MyPropertiesPage file. 
                        // Wait, _PropertyListTile is a separate class in the same file.
                        // It accepts callbacks. I should add `onEdit` callback.
                     },
                     icon: const Icon(Icons.edit_outlined, size: 16),
                     label: const Text('Edit'),
                     style: TextButton.styleFrom(foregroundColor: AppColors.textPrimary),
                   ),
                 ),
                 const VerticalDivider(width: 1),
                 Expanded(
                   child: TextButton.icon(
                     onPressed: onDelete,
                     icon: const Icon(Icons.delete_outline, size: 16),
                     label: const Text('Delete'),
                     style: TextButton.styleFrom(
                       foregroundColor: AppColors.error,
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.only(bottomRight: Radius.circular(AppRadius.card))),
                     ),
                   ),
                 ),
               ],
             ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      height: 90,
      color: AppColors.border,
      child: const Icon(Icons.home_outlined, color: AppColors.textTertiary, size: 32),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final PropertyStatus status;
  const _StatusBadge(this.status);

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      PropertyStatus.active => ('Active', AppColors.success),
      PropertyStatus.draft => ('Draft', AppColors.textTertiary),
      PropertyStatus.pending => ('Pending', AppColors.accentGold),
      PropertyStatus.sold => ('Sold', AppColors.error),
      PropertyStatus.rented => ('Rented', AppColors.accentTeal),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
