import 'package:flutter/material.dart';
import 'package:playlist_maker/view/top_songs_screen.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../view_model/navigation_provider.dart';
import '../view_model/regions_provider.dart';

class RegionsScreen extends StatelessWidget {
  const RegionsScreen({super.key});

  // Constant gradient for country cards
  final LinearGradient cardGradient = const LinearGradient(
    colors: [
      Color(0xFF1DB954),
      Color(0xFF0A1D12),
      Colors.black,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  Widget build(BuildContext context) {
    final rp = Provider.of<RegionsProvider>(context, listen: false);
    final width = MediaQuery.of(context).size.width;
    final padding = width * 0.04;
    final radius = width * 0.06;
    final flagSize = width * 0.12;
    final titleFont = width * 0.045;
    final subtitleFont = width * 0.03;
    final navProvider = context.watch<NavigationProvider>();
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navProvider.currentIndex,
        onTap: (index) => navProvider.onItemTapped(context, index),
        backgroundColor: Colors.black,
        selectedItemColor: const Color(0xFF1DB954),
        unselectedItemColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.category_outlined), label: "Regions"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.black,
              Color(0xFF0A1D12),
              Color(0xFF1DB954),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.only(bottom: padding),
                  child: Row(
                    children: [
                      Icon(LucideIcons.globe, color: Color(0xFF1DB954), size: width * 0.08),
                      SizedBox(width: padding * 0.5),
                      Text(
                        'Regions',
                        style: TextStyle(
                          fontSize: width * 0.07,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Select a region to view charts',
                  style: TextStyle(color: Colors.grey, fontSize: subtitleFont),
                ),
                SizedBox(height: padding),

                // FutureBuilder for regions
                Expanded(
                  child: FutureBuilder<List>(
                    future: rp.region_names(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.green),
                        );
                      } else if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Error: ${snapshot.error}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        );
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                          child: Text(
                            'No regions found',
                            style: TextStyle(color: Colors.white),
                          ),
                        );
                      }

                      final regions = snapshot.data!;

                      return GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: padding,
                          mainAxisSpacing: padding,
                          childAspectRatio: 1,
                        ),
                        itemCount: regions.length,
                        itemBuilder: (context, index) {
                          final region = regions[index];

                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TopSongsScreen(
                                    region: region['name'], // Pass the selected region
                                  ),
                                ),
                              );
                              print("Selected region: ${region['name']}");
                            },
                            child: Stack(
                              children: [
                                // Gradient background
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: cardGradient,
                                    borderRadius: BorderRadius.circular(radius),
                                    border: Border.all(color: Colors.grey.shade700),
                                  ),
                                  padding: EdgeInsets.all(padding * 0.6),
                                ),
                                // Content
                                Padding(
                                  padding: EdgeInsets.all(padding),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        iso2ToEmoji(region['iso2'] ?? ''),
                                        style: TextStyle(fontSize: flagSize),
                                      ),
                                      SizedBox(height: padding * 0.5),
                                      Text(
                                        region['name'] ?? '',
                                        style: TextStyle(
                                          fontSize: titleFont,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: padding * 0.2),
                                      Row(
                                        children: [
                                          Icon(LucideIcons.trendingUp, color: Colors.white, size: subtitleFont),
                                          SizedBox(width: width * 0.01),
                                          Text(
                                            'Billboard Chart',
                                            style: TextStyle(color: Colors.green, fontSize: subtitleFont),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                // Billboard icon indicator
                                Positioned(
                                  top: padding * 0.5,
                                  right: padding * 0.5,
                                  child: Container(
                                    width: width * 0.08,
                                    height: width * 0.08,
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(LucideIcons.trendingUp, color: Colors.white, size: subtitleFont),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper to convert ISO2 code to emoji flag
  String iso2ToEmoji(String isoCode) {
    return isoCode.toUpperCase().runes
        .map((r) => String.fromCharCode(r + 127397))
        .join();
  }
}
