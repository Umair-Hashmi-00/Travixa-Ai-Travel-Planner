import 'package:flutter/material.dart';
import '../../../../core/widgets/state_views.dart';

/// Favorites tab: saved hotels, attractions, restaurants, and trips.
/// Backed by Hive's `favorites_box` (see [LocalStorageService]) — kept as
/// a tabbed shell here so each category's data source can be wired in
/// independently as those features are built out.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Favorites'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Hotels'),
              Tab(text: 'Attractions'),
              Tab(text: 'Restaurants'),
              Tab(text: 'Trips'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            EmptyStateView(
              title: 'No favorite hotels',
              message: 'Tap the heart icon on any hotel to save it here.',
              icon: Icons.hotel_outlined,
            ),
            EmptyStateView(
              title: 'No favorite attractions',
              message: 'Save attractions you want to revisit or plan around.',
              icon: Icons.attractions_outlined,
            ),
            EmptyStateView(
              title: 'No favorite restaurants',
              message: 'Bookmark restaurants from your itinerary to find them fast.',
              icon: Icons.restaurant_outlined,
            ),
            EmptyStateView(
              title: 'No favorite trips',
              message: 'Star a saved trip to pin it here.',
              icon: Icons.card_travel_outlined,
            ),
          ],
        ),
      ),
    );
  }
}
