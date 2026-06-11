import 'package:flutter/material.dart';
import '../../../../core/di/injection_container.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../properties/domain/entities/property.dart';
import '../../../properties/domain/repositories/property_repository.dart';
import '../../../properties/data/repositories/property_repository_impl.dart';
import '../../../properties/presentation/widgets/property_card.dart';

class FavoritesPage extends StatefulWidget {
  final Set<String> favoriteIds;
  final Function(PropertyEntity) onPropertyTap;
  final Function(PropertyEntity) onRemoveFavorite;

  const FavoritesPage({
    super.key,
    required this.favoriteIds,
    required this.onPropertyTap,
    required this.onRemoveFavorite,
  });

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}


class _FavoritesPageState extends State<FavoritesPage> {
  final PropertyRepository _repo = sl<PropertyRepository>();
  List<PropertyEntity> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  @override
  void didUpdateWidget(FavoritesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.favoriteIds != widget.favoriteIds) {
      _loadFavorites();
    }
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    final result = await _repo.getProperties();
    if (mounted) {
      setState(() {
        final all = result.fold((_) => <PropertyEntity>[], (p) => p);
        _favorites = all.where((p) => widget.favoriteIds.contains(p.id)).toList();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Favorites'),
        actions: [
          if (_favorites.isNotEmpty)
            TextButton(
              onPressed: () {
                for (final p in _favorites) {
                  widget.onRemoveFavorite(p);
                }
              },
              child: Text(
                'Remove All',
                style: AppTextStyles.buttonSmall.copyWith(color: AppColors.error),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const PropertyListShimmer()
          : _favorites.isEmpty
              ? EmptyStateWidget(
                  title: 'No Favorites Yet',
                  subtitle: 'Save properties you love to find them easily',
                  icon: Icons.favorite_border_rounded,
                  ctaLabel: 'Start Exploring',
                  onCtaTap: () {},
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: _favorites.length,
                  itemBuilder: (context, index) {
                    final property = _favorites[index];
                    return Dismissible(
                      key: Key(property.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(AppRadius.card),
                        ),
                        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
                      ),
                      onDismissed: (_) => widget.onRemoveFavorite(property),
                      child: PropertyCard(
                        property: property,
                        onTap: () => widget.onPropertyTap(property),
                        onFavoriteTap: () => widget.onRemoveFavorite(property),
                        isFavorite: true,
                      ),
                    );
                  },
                ),
    );
  }
}
