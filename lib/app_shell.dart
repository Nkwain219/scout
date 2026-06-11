import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_text_styles.dart';
import 'core/constants/app_spacing.dart';
import 'core/di/injection_container.dart';
import 'features/authentication/domain/entities/user.dart';
import 'features/authentication/presentation/bloc/auth_bloc.dart';
import 'features/authentication/presentation/bloc/auth_event.dart';
import 'features/authentication/presentation/bloc/auth_state.dart';
import 'features/authentication/presentation/pages/welcome_page.dart';
import 'features/authentication/presentation/pages/login_page.dart';
import 'features/authentication/presentation/pages/signup_page.dart';
import 'features/authentication/presentation/pages/role_selection_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/properties/domain/entities/property.dart';
import 'features/properties/presentation/pages/property_detail_page.dart';
import 'features/properties/presentation/pages/property_search_page.dart';
import 'features/properties/presentation/pages/my_properties_page.dart';
import 'features/properties/presentation/pages/add_property_page.dart';
import 'features/favorites/data/services/favorites_service.dart';
import 'features/favorites/presentation/pages/favorites_page.dart';
import 'features/bookings/presentation/pages/booking_list_page.dart';
import 'features/bookings/presentation/pages/booking_page.dart';
import 'features/profile/presentation/pages/profile_page.dart';
import 'features/profile/presentation/pages/edit_profile_page.dart';




/// The main app shell that handles navigation and state
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _authFlowKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthInitialState || state is AuthLoadingState) {
          // Only show splash if we really are initializing. 
          // If we removed AuthLoadingState from operations, this might be fine, but let's be safe.
          return const _SplashScreen();
        }
        if (state is AuthUnauthenticatedState || state is AuthErrorState) {
          return _AuthFlow(key: _authFlowKey);
        }
        if (state is AuthAuthenticatedState) {
          return _MainApp(user: state.user);
        }
        if (state is AuthGuestState) {
          return _MainApp(user: null);
        }
        // Fallback
        return _MainApp(user: null);
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.home_rounded, color: AppColors.accentGold, size: 56),
            SizedBox(height: AppSpacing.md),
            Text(
              'Scout',
              style: TextStyle(
                fontFamily: 'PlayfairDisplay',
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              'Find Your Perfect Home',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: Color(0x99FFFFFF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthFlow extends StatefulWidget {
  const _AuthFlow({super.key});

  @override
  State<_AuthFlow> createState() => _AuthFlowState();
}

class _AuthFlowState extends State<_AuthFlow> {
  String _currentScreen = 'welcome';

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Auth state changes handled by AppShell
      },
      child: Navigator(
        pages: [
          MaterialPage(
            child: WelcomePage(
              onSignUp: () => setState(() => _currentScreen = 'signup'),
              onLogin: () => setState(() => _currentScreen = 'login'),
              onContinueAsGuest: () {
                // Navigate to main app as guest
                context.read<AuthBloc>().add(const AuthGuestLoginEvent());
              },
            ),
          ),
          if (_currentScreen == 'login')
            MaterialPage(
              child: LoginPage(
                onSignUp: () => setState(() => _currentScreen = 'signup'),
                onForgotPassword: () {},
              ),
            ),
          if (_currentScreen == 'signup')
            MaterialPage(
              child: RoleSelectionPage(),
            ),
        ],
        onPopPage: (route, result) {
          if (!route.didPop(result)) return false;
          setState(() => _currentScreen = 'welcome');
          return true;
        },
      ),
    );
  }
}

class _MainApp extends StatefulWidget {
  final UserEntity? user;

  const _MainApp({this.user});

  @override
  State<_MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<_MainApp> {
  int _currentIndex = 0;
  Set<String> _favoriteIds = {};
  String? _selectedPropertyId;
  String? _bookingPropertyId;
  bool _showSearch = false;
  bool _showEditProfile = false;
  bool _showMyProperties = false;
  bool _showAddProperty = false;

  // Firestore-backed favorites service
  final FavoritesService _favoritesService = sl<FavoritesService>();

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final ids = await _favoritesService.getFavorites();
    if (mounted) setState(() => _favoriteIds = ids);
  }

  Future<void> _toggleFavorite(PropertyEntity property) async {
    final wasAdded = _favoriteIds.contains(property.id);
    // Optimistic update
    setState(() {
      final newSet = Set<String>.from(_favoriteIds);
      if (wasAdded) {
        newSet.remove(property.id);
      } else {
        newSet.add(property.id);
      }
      _favoriteIds = newSet;
    });
    // Persist to Firestore (no-op if not logged in)
    if (wasAdded) {
      await _favoritesService.removeFavorite(property.id);
    } else {
      await _favoritesService.addFavorite(property.id);
    }
  }


  void _openProperty(PropertyEntity property) {
    setState(() => _selectedPropertyId = property.id);
  }

  void _openBooking(String propertyId) {
    if (widget.user == null) {
      _showGuestConversionSheet();
      return;
    }
    setState(() => _bookingPropertyId = propertyId);
  }

  void _showGuestConversionSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xlarge)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const Icon(Icons.home_rounded, size: 48, color: AppColors.primaryDark),
            const SizedBox(height: AppSpacing.md),
            Text('Join Scout Today', style: AppTextStyles.headingMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Create an account to book viewings and save your favorite properties',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            _BenefitRow(icon: Icons.calendar_today_rounded, text: 'Book property viewings instantly'),
            const SizedBox(height: AppSpacing.sm),
            _BenefitRow(icon: Icons.favorite_rounded, text: 'Save and compare your favorites'),
            const SizedBox(height: AppSpacing.sm),
            _BenefitRow(icon: Icons.notifications_rounded, text: 'Get notified about new listings'),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.read<AuthBloc>().add(const AuthLogoutEvent());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.button)),
              ),
              child: const Text('Create Account', style: AppTextStyles.button),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Show booking page
    if (_bookingPropertyId != null) {
      return BookingPage(
        propertyId: _bookingPropertyId!,
        onSuccess: () {
          setState(() {
            _bookingPropertyId = null;
            _selectedPropertyId = null;
            _currentIndex = 3; // Navigate to bookings tab
          });
        },
        onBack: () => setState(() => _bookingPropertyId = null),
      );
    }

    // Show property detail
    if (_selectedPropertyId != null) {
      return PropertyDetailPage(
        propertyId: _selectedPropertyId!,
        isFavorite: _favoriteIds.contains(_selectedPropertyId),
        onBackTap: () => setState(() => _selectedPropertyId = null),
        onFavoriteTap: (isFav) {
          setState(() {
            if (isFav) {
              _favoriteIds.add(_selectedPropertyId!);
            } else {
              _favoriteIds.remove(_selectedPropertyId!);
            }
          });
        },
        onBookTap: () => _openBooking(_selectedPropertyId!),
      );
    }

    // Show edit profile
    if (_showEditProfile) {
      return EditProfilePage(
        onBack: () => setState(() => _showEditProfile = false),
      );
    }

    // Show my properties (agent)
    if (_showMyProperties) {
      return MyPropertiesPage(
        onBack: () => setState(() => _showMyProperties = false),
        onAddProperty: () => setState(() {
          _showMyProperties = false;
          _showAddProperty = true;
        }),
      );
    }

    // Show add property
    if (_showAddProperty) {
      return AddPropertyPage(
        onBack: () => setState(() {
          _showAddProperty = false;
          _showMyProperties = true;
        }),
        onSuccess: () => setState(() {
          _showAddProperty = false;
          _showMyProperties = true;
        }),
      );
    }

    // Show search page
    if (_showSearch) {
      return SearchPage(
        favoriteIds: _favoriteIds,
        onPropertyTap: _openProperty,
        onFavoriteTap: _toggleFavorite,
        onBack: () => setState(() => _showSearch = false),
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Home
          HomePage(
            favoriteIds: _favoriteIds,
            onPropertyTap: _openProperty,
            onFavoriteTap: _toggleFavorite,
            onSearchTap: () => setState(() => _showSearch = true),
            onViewAllTap: () {},
          ),
          // Search
          SearchPage(
            favoriteIds: _favoriteIds,
            onPropertyTap: _openProperty,
            onFavoriteTap: _toggleFavorite,
            onBack: () => setState(() => _currentIndex = 0),
          ),
          // Favorites
          FavoritesPage(
            favoriteIds: _favoriteIds,
            onPropertyTap: _openProperty,
            onRemoveFavorite: _toggleFavorite,
          ),
          // Bookings
          BookingsPage(userId: widget.user?.id ?? 'guest'),
          // Profile
          ProfilePage(
            onEditProfile: () => setState(() => _showEditProfile = true),
            onMyBookings: () => setState(() => _currentIndex = 3),
            onMyProperties: () => setState(() => _showMyProperties = true),
            onSignIn: () => context.read<AuthBloc>().add(const AuthLogoutEvent()),
            onSignUp: () => context.read<AuthBloc>().add(const AuthLogoutEvent()),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: Icons.home_rounded, label: 'Home', index: 0, currentIndex: _currentIndex, onTap: (i) => setState(() => _currentIndex = i)),
              _NavItem(icon: Icons.search_rounded, label: 'Search', index: 1, currentIndex: _currentIndex, onTap: (i) => setState(() => _currentIndex = i)),
              _NavItem(icon: Icons.favorite_rounded, label: 'Favorites', index: 2, currentIndex: _currentIndex, onTap: (i) => setState(() => _currentIndex = i), badge: _favoriteIds.length),
              _NavItem(icon: Icons.calendar_today_rounded, label: 'Bookings', index: 3, currentIndex: _currentIndex, onTap: (i) => setState(() => _currentIndex = i)),
              _NavItem(icon: Icons.person_rounded, label: 'Profile', index: 4, currentIndex: _currentIndex, onTap: (i) => setState(() => _currentIndex = i)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int currentIndex;
  final Function(int) onTap;
  final int badge;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryDark.withValues(alpha: 0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  color: isSelected ? AppColors.primaryDark : AppColors.textTertiary,
                  size: 24,
                ),
                if (badge > 0)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          badge > 9 ? '9+' : '$badge',
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? AppColors.primaryDark : AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _BenefitRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.accentGold.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.accentGold, size: 16),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(text, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}
