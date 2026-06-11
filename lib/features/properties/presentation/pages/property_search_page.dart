import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../properties/domain/entities/property.dart';
import '../../../properties/domain/repositories/property_repository.dart';
import '../../../properties/data/repositories/property_repository_impl.dart';
import '../../../properties/presentation/widgets/property_card.dart';

class SearchPage extends StatefulWidget {
  final Function(PropertyEntity) onPropertyTap;
  final Function(PropertyEntity) onFavoriteTap;
  final VoidCallback onBack;
  final Set<String> favoriteIds;

  const SearchPage({
    super.key,
    required this.onPropertyTap,
    required this.onFavoriteTap,
    required this.onBack,
    required this.favoriteIds,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final PropertyRepository _repo = sl<PropertyRepository>();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<PropertyEntity> _results = [];
  bool _isSearching = false;
  bool _hasSearched = false;
  String _query = '';

  final List<String> _recentSearches = ['Bamenda', 'Douala', 'Yaoundé', 'Buea'];
  final List<String> _popularSearches = ['Apartment for Rent', 'Land for Sale', 'Student Room', 'House in Limbe'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _hasSearched = false;
        _isSearching = false;
      });
      return;
    }
    setState(() => _isSearching = true);
    final result = await _repo.searchProperties(query);
    if (mounted) {
      setState(() {
        _results = result.fold((_) => [], (p) => p);
        _isSearching = false;
        _hasSearched = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Container(
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.backgroundSecondary,
            borderRadius: BorderRadius.circular(AppRadius.large),
            border: Border.all(color: AppColors.border),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _focusNode,
            onChanged: (q) {
              setState(() => _query = q);
              if (q.length > 2) _search(q);
              if (q.isEmpty) _search('');
            },
            onSubmitted: _search,
            style: AppTextStyles.bodyMedium,
            decoration: InputDecoration(
              hintText: 'Search location, property name...',
              hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textTertiary, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textTertiary),
                      onPressed: () {
                        _searchController.clear();
                        _search('');
                      },
                    )
                  : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              fillColor: Colors.transparent,
              filled: false,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: widget.onBack,
        ),
      ),
      body: _isSearching
          ? const PropertyListShimmer()
          : !_hasSearched
              ? _buildSuggestions()
              : _results.isEmpty
                  ? EmptyStateWidget(
                      title: 'No Results Found',
                      subtitle: 'Try adjusting your search or use different keywords',
                      icon: Icons.search_off_rounded,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: _results.length,
                      itemBuilder: (context, index) => PropertyCard(
                        property: _results[index],
                        onTap: () => widget.onPropertyTap(_results[index]),
                        onFavoriteTap: () => widget.onFavoriteTap(_results[index]),
                        isFavorite: widget.favoriteIds.contains(_results[index].id),
                      ),
                    ),
    );
  }

  Widget _buildSuggestions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Searches', style: AppTextStyles.headingSmall.copyWith(fontSize: 16)),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: _recentSearches.map((s) => _SearchChip(
              label: s,
              icon: Icons.history_rounded,
              onTap: () {
                _searchController.text = s;
                _search(s);
              },
              onRemove: () => setState(() => _recentSearches.remove(s)),
            )).toList(),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Popular Searches', style: AppTextStyles.headingSmall.copyWith(fontSize: 16)),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: _popularSearches.map((s) => _SearchChip(
              label: s,
              icon: Icons.trending_up_rounded,
              onTap: () {
                _searchController.text = s;
                _search(s);
              },
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _SearchChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  const _SearchChip({
    required this.label,
    required this.icon,
    required this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.textTertiary),
            const SizedBox(width: AppSpacing.xs),
            Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
            if (onRemove != null) ...[
              const SizedBox(width: AppSpacing.xs),
              GestureDetector(
                onTap: onRemove,
                child: const Icon(Icons.close_rounded, size: 14, color: AppColors.textTertiary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
