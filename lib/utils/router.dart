import 'package:go_router/go_router.dart';
import '../screens/home_screen.dart';
import '../screens/clothing_list_screen.dart';
import '../screens/clothing_add_screen.dart';
import '../screens/outfit_list_screen.dart';
import '../screens/outfit_create_screen.dart';
import '../screens/outfit_tag_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/clothing',
      builder: (context, state) => const ClothingListScreen(),
    ),
    GoRoute(
      path: '/clothing/add',
      builder: (context, state) => const ClothingAddScreen(),
    ),
    GoRoute(
      path: '/clothing/edit/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return ClothingAddScreen(clothingId: id);
      },
    ),
    GoRoute(
      path: '/outfits',
      builder: (context, state) => const OutfitListScreen(),
    ),
    GoRoute(
      path: '/outfits/create',
      builder: (context, state) => const OutfitCreateScreen(),
    ),
    GoRoute(
      path: '/outfits/tag/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return OutfitTagScreen(outfitId: id);
      },
    ),
  ],
);

