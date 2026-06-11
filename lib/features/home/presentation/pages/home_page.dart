import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../authentication/domain/entities/user.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../properties/domain/entities/property.dart';
import '../../../properties/domain/repositories/property_repository.dart';
import '../../../properties/data/repositories/property_repository_impl.dart';
import '../../../properties/presentation/widgets/property_card.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class HomePage extends StatefulWidget {
  final Function(PropertyEntity) onPropertyTap;
  final Function(PropertyEntity) onFavoriteTap;
  final VoidCallback onSearchTap;
  final VoidCallback onViewAllTap;
  final Set<String> favoriteIds;

  const HomePage({
    super.key,
    required this.onPropertyTap,
    required this.onFavoriteTap,
    required this.onSearchTap,
    required this.onViewAllTap,
    required this.favoriteIds,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PropertyRepository _propertyRepo = sl<PropertyRepository>();
  List<PropertyEntity> _featured = [];
  List<PropertyEntity> _allProperties = [];
  bool _isLoading = true;
  String _selectedCategory = 'All';
  final PageController _pageController = PageController();
  int _currentPage = 0;

  int _unreadNotifications = 0;

  final List<String> _categories = ['All', 'Buy', 'Rent', 'House', 'Apartment', 'Villa', 'Land', 'Commercial'];
  String _selectedCity = 'All';
  final List<String> _cities = ['All', 'Bamenda', 'Douala', 'Yaoundé', 'Buea', 'Limbe'];


  void _onNotificationStoreChanged() {
    if (mounted) setState(() => _unreadNotifications = NotificationStore.instance.unreadCount);
  }

  @override
  void initState() {
    super.initState();
    _loadData();
    _unreadNotifications = NotificationStore.instance.unreadCount;
    NotificationStore.instance.addListener(_onNotificationStoreChanged);
  }

  @override
  void dispose() {
    _pageController.dispose();
    NotificationStore.instance.removeListener(_onNotificationStoreChanged);
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final featuredResult = await _propertyRepo.getFeaturedProperties();
      final allResult = await _propertyRepo.getProperties();
      if (mounted) {
        setState(() {
          _featured = featuredResult.fold((_) => [], (p) => p);
          _allProperties = allResult.fold((_) => [], (p) => p);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load properties. Please check your connection.'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  List<PropertyEntity> get _filteredProperties {
    var list = _allProperties;
    // Filter by city
    if (_selectedCity != 'All') {
      list = list.where((p) =>
        p.address.city.toLowerCase().contains(_selectedCity.toLowerCase()) ||
        p.address.state.toLowerCase().contains(_selectedCity.toLowerCase())
      ).toList();
    }
    // Filter by category
    switch (_selectedCategory) {
      case 'Buy':
        return list.where((p) => p.listingType == ListingType.sale).toList();
      case 'Rent':
        return list.where((p) => p.listingType == ListingType.rent).toList();
      case 'House':
        return list.where((p) => p.propertyType == PropertyType.house).toList();
      case 'Apartment':
        return list.where((p) => p.propertyType == PropertyType.apartment).toList();
      case 'Villa':
        return list.where((p) => p.propertyType == PropertyType.villa).toList();
      case 'Land':
        return list.where((p) => p.propertyType == PropertyType.land).toList();
      case 'Commercial':
        return list.where((p) => p.propertyType == PropertyType.commercial).toList();
      default:
        return list;
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppColors.primaryDark,
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              floating: true,
              backgroundColor: AppColors.background,
              elevation: 0,
              scrolledUnderElevation: 0,
              title: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primaryDark,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.home_rounded, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Scout',
                    style: AppTextStyles.headingSmall.copyWith(
                      fontFamily: 'PlayfairDisplay',
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
              actions: [
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const NotificationsPage()),
                        );
                        // Refresh unread count after returning
                        if (mounted) setState(() => _unreadNotifications = NotificationStore.instance.unreadCount);
                      },
                    ),
                    if (_unreadNotifications > 0)
                      Positioned(
                        right: 10,
                        top: 10,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        final name = state is AuthAuthenticatedState
                            ? state.user.name.split(' ').first
                            : 'Guest';
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, $name 👋',
                              style: AppTextStyles.displaySmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                const Icon(Icons.location_on_outlined, size: 14, color: AppColors.accentGold),
                                const SizedBox(width: 4),
                                Text(
                                  'Bamenda, Cameroon 🇨🇲',
                                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                                ),

                              ],
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Search bar
                    GestureDetector(
                      onTap: widget.onSearchTap,
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.backgroundSecondary,
                          borderRadius: BorderRadius.circular(AppRadius.large),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                              child: Icon(Icons.search_rounded, color: AppColors.textTertiary, size: 22),
                            ),
                            Expanded(
                              child: Text(
                                'Search location, property name...',
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.all(6),
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.primaryDark,
                                borderRadius: BorderRadius.circular(AppRadius.medium),
                              ),
                              child: const Icon(Icons.tune_rounded, color: Colors.white, size: 18),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Featured Properties
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Featured Properties', style: AppTextStyles.headingSmall),
                        TextButton(
                          onPressed: widget.onViewAllTap,
                          child: Text(
                            'View All',
                            style: AppTextStyles.buttonSmall.copyWith(color: AppColors.accentTeal),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
            ),

            // Featured carousel
            SliverToBoxAdapter(
              child: SizedBox(
                height: 220,
                child: _isLoading
                    ? ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        itemCount: 3,
                        itemBuilder: (_, __) => const FeaturedCardShimmer(),
                      )
                    : _featured.isEmpty
                        ? const Center(child: Text('No featured properties'))
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                            itemCount: _featured.length,
                            itemBuilder: (context, index) => FeaturedPropertyCard(
                              property: _featured[index],
                              onTap: () => widget.onPropertyTap(_featured[index]),
                              onFavoriteTap: () => widget.onFavoriteTap(_featured[index]),
                              isFavorite: widget.favoriteIds.contains(_featured[index].id),
                            ),
                          ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.xl),

                    // Categories
                    Text('Explore by Type', style: AppTextStyles.headingSmall),
                    const SizedBox(height: AppSpacing.md),
                    _buildCategoryGrid(),

                    const SizedBox(height: AppSpacing.xl),

                    // City quick-filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _cities.map((city) {
                          final isSelected = _selectedCity == city;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedCity = city),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: AppSpacing.sm),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.accentGold : AppColors.backgroundSecondary,
                                borderRadius: BorderRadius.circular(AppRadius.chip),
                                border: Border.all(
                                  color: isSelected ? AppColors.accentGold : AppColors.border,
                                ),
                              ),
                              child: Text(
                                city,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: isSelected ? Colors.white : AppColors.textSecondary,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.md),

                    // Type quick-filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((cat) {
                          final isSelected = _selectedCategory == cat;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedCategory = cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: AppSpacing.sm),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primaryDark : AppColors.backgroundSecondary,
                                borderRadius: BorderRadius.circular(AppRadius.chip),
                                border: Border.all(
                                  color: isSelected ? AppColors.primaryDark : AppColors.border,
                                ),
                              ),
                              child: Text(
                                cat,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: isSelected ? Colors.white : AppColors.textSecondary,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Properties list
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Properties', style: AppTextStyles.headingSmall),
                        Text(
                          '${_filteredProperties.length} listings',
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
            ),

            // Properties list
            if (_isLoading)
              const SliverToBoxAdapter(child: PropertyListShimmer())
            else if (_filteredProperties.isEmpty)
              SliverToBoxAdapter(
                child: EmptyStateWidget(
                  title: 'No Properties Found',
                  subtitle: 'Try a different category or check back later',
                  icon: Icons.home_work_outlined,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => PropertyCard(
                      property: _filteredProperties[index],
                      onTap: () => widget.onPropertyTap(_filteredProperties[index]),
                      onFavoriteTap: () => widget.onFavoriteTap(_filteredProperties[index]),
                      isFavorite: widget.favoriteIds.contains(_filteredProperties[index].id),
                    ),
                    childCount: _filteredProperties.length,
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    final categories = [
      {'icon': Icons.home_rounded, 'label': 'House', 'color': AppColors.accentTeal},
      {'icon': Icons.apartment_rounded, 'label': 'Apartment', 'color': AppColors.accentGold},
      {'icon': Icons.villa_rounded, 'label': 'Villa', 'color': AppColors.accentSage},
      {'icon': Icons.business_rounded, 'label': 'Commercial', 'color': AppColors.primaryMedium},
      {'icon': Icons.landscape_rounded, 'label': 'Land', 'color': const Color(0xFF8D6E63)},
    ];


    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        childAspectRatio: 0.85,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        return GestureDetector(
          onTap: () => setState(() => _selectedCategory = cat['label'] as String),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: (cat['color'] as Color).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                child: Icon(cat['icon'] as IconData, color: cat['color'] as Color, size: 26),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                cat['label'] as String,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}
