import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../logic/providers/auth_provider.dart';
import '../ui/screens/login_screen.dart';
import '../ui/screens/dashboard_screen.dart';
import '../ui/screens/signup_screen.dart';
import '../ui/screens/marketplace_screen.dart';
import '../ui/screens/chat_screen.dart';
import '../ui/screens/profile_screen.dart';
import '../ui/screens/farmer/soil_analysis_screen.dart';
import '../ui/screens/farmer/fire_detection_screen.dart';
import '../ui/screens/farmer/cart_screen.dart';
import '../ui/screens/farmer/product_details_screen.dart';
import '../data/models/product_model.dart';
import '../ui/screens/vendor/vendor_overview_screen.dart';
import '../ui/screens/shared/settings_screen.dart';
import '../ui/screens/farmer/productivity_prediction_screen.dart';
import '../ui/screens/farmer/historical_analysis_screen.dart';
import '../ui/screens/farmer/pest_prediction_screen.dart';
import '../ui/screens/farmer/reports_screen.dart';
import '../ui/screens/farmer/productivity_charts_screen.dart';
import '../ui/screens/farmer/catalogo_screen.dart';
import '../ui/screens/farmer/company_profile_screen.dart';
import '../ui/screens/farmer/product_comparison_screen.dart';
import '../ui/screens/farmer/checkout_screen.dart';
import '../ui/screens/farmer/my_orders_screen.dart';
import '../ui/screens/vendor/vendor_catalog_screen.dart';
import '../ui/screens/vendor/vendor_orders_screen.dart';
import '../ui/screens/vendor/vendor_wallet_screen.dart';
import '../ui/screens/vendor/vendor_crm_screen.dart';
import '../ui/screens/vendor/vendor_marketing_screen.dart';
import '../ui/screens/vendor/vendor_inventory_screen.dart';
import '../ui/screens/vendor/vendor_calendar_screen.dart';
import '../ui/screens/vendor/vendor_support_screen.dart';
import '../ui/screens/vendor/vendor_integrations_screen.dart';
import '../ui/screens/vendor/vendor_storefront_screen.dart';
import '../ui/screens/shared/help_screen.dart';
import '../ui/screens/shared/notifications_screen.dart';
import '../ui/screens/shared/pricing_screen.dart';
import '../ui/screens/shared/success_screen.dart';
import '../ui/screens/shared/personal_data_screen.dart';
import '../ui/screens/shared/my_areas_screen.dart';

// New Support Screens
import '../ui/screens/farmer/support_list_screen.dart';
import '../ui/screens/farmer/create_ticket_screen.dart';
import '../ui/screens/farmer/support_chat_screen.dart';

// New Vendor Screens
import '../ui/screens/vendor/vendor_product_form_screen.dart';
import '../ui/screens/vendor/vendor_sponsor_screen.dart';
import '../ui/screens/vendor/vendor_coupons_screen.dart';
import '../ui/screens/vendor/vendor_settings_screen.dart';

class AppRouter {
  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/login',
      refreshListenable: authProvider,
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        ),
        GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
        GoRoute(path: '/signup', builder: (context, state) => const SignupScreen()),
        GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen()),
        GoRoute(path: '/notifications', builder: (context, state) => const NotificationsScreen()),
        GoRoute(path: '/help', builder: (context, state) => const HelpScreen()),
        GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
        GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
        GoRoute(path: '/personal-data', builder: (context, state) => const PersonalDataScreen()),
        GoRoute(path: '/my-areas', builder: (context, state) => const MyAreasScreen()),
        GoRoute(path: '/pricing', builder: (context, state) => const PricingScreen()),
        GoRoute(path: '/success', builder: (context, state) => const SuccessScreen()),

        // Farmer Tools
        GoRoute(path: '/soil-analysis', builder: (context, state) => const SoilAnalysisScreen()),
        GoRoute(path: '/fire-detection', builder: (context, state) => const FireDetectionScreen()),
        GoRoute(path: '/productivity-prediction', builder: (context, state) => const ProductivityPredictionScreen()),
        GoRoute(path: '/productivity-charts', builder: (context, state) => const ProductivityChartsScreen()),
        GoRoute(path: '/historical-analysis', builder: (context, state) => const HistoricalAnalysisScreen()),
        GoRoute(path: '/pest-prediction', builder: (context, state) => const PestPredictionScreen()),
        GoRoute(path: '/reports', builder: (context, state) => const ReportsScreen()),
        GoRoute(path: '/catalogo', builder: (context, state) => const CatalogoScreen()),

        // Marketplace
        GoRoute(path: '/marketplace', builder: (context, state) => const MarketplaceScreen()),
        GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),
        GoRoute(path: '/checkout', builder: (context, state) => const CheckoutScreen()),
        GoRoute(path: '/my-orders', builder: (context, state) => const MyOrdersScreen()),
        GoRoute(
          path: '/product-details',
          builder: (context, state) {
            final product = state.extra as ProductModel;
            return ProductDetailsScreen(product: product);
          },
        ),
        GoRoute(
          path: '/compare',
          builder: (context, state) {
            final products = state.extra as List<ProductModel>;
            return ProductComparisonScreen(products: products);
          },
        ),
        GoRoute(
          path: '/company-profile',
          builder: (context, state) {
            final companyId = state.extra as int;
            return CompanyProfileScreen(companyId: companyId);
          },
        ),

        // AI
        GoRoute(
          path: '/chat',
          builder: (context, state) {
            final machineryId = state.extra as int?;
            return ChatScreen(machineryId: machineryId);
          },
        ),

        // Support (Farmer)
        GoRoute(path: '/support', builder: (context, state) => const SupportListScreen()),
        GoRoute(path: '/support/create', builder: (context, state) => const CreateTicketScreen()),
        GoRoute(
          path: '/support/ticket/:id',
          builder: (context, state) {
            final ticketId = state.pathParameters['id']!;
            return SupportChatScreen(ticketId: ticketId);
          },
        ),

        // Vendor Portal
        GoRoute(path: '/company', builder: (context, state) => const VendorOverviewScreen()),
        GoRoute(path: '/vendor-catalog', builder: (context, state) => const VendorCatalogScreen()),
        GoRoute(
          path: '/vendor-catalog/form',
          builder: (context, state) {
            final productId = state.extra as int?;
            return VendorProductFormScreen(productId: productId);
          },
        ),
        GoRoute(path: '/vendor-sponsor', builder: (context, state) => const VendorSponsorScreen()),
        GoRoute(path: '/vendor-coupons', builder: (context, state) => const VendorCouponsScreen()),
        GoRoute(path: '/vendor-settings', builder: (context, state) => const VendorSettingsScreen()),
        GoRoute(path: '/vendor-orders', builder: (context, state) => const VendorOrdersScreen()),
        GoRoute(path: '/vendor-wallet', builder: (context, state) => const VendorWalletScreen()),
        GoRoute(path: '/vendor-crm', builder: (context, state) => const VendorCrmScreen()),
        GoRoute(path: '/vendor-marketing', builder: (context, state) => const VendorMarketingScreen()),
        GoRoute(path: '/vendor-inventory', builder: (context, state) => const VendorInventoryScreen()),
        GoRoute(path: '/vendor-calendar', builder: (context, state) => const VendorCalendarScreen()),
        GoRoute(path: '/vendor-support', builder: (context, state) => const VendorSupportScreen()),
        GoRoute(path: '/vendor-integrations', builder: (context, state) => const VendorIntegrationsScreen()),
        GoRoute(path: '/vendor-storefront', builder: (context, state) => const VendorStorefrontScreen()),
      ],
      redirect: (context, state) {
        if (!authProvider.isInitialized) {
          return '/splash';
        }

        final loggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/signup' || state.matchedLocation == '/splash';

        if (!authProvider.isAuthenticated && !loggingIn) {
          return '/login';
        }
        if (authProvider.isAuthenticated && loggingIn) {
          final role = authProvider.user?.role?.toLowerCase();
          if (role == 'company') return '/company';
          return '/dashboard';
        }
        return null;
      },
    );
  }
}
