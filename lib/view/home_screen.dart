import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:playlist_maker/view/ui_helper.dart';
import 'package:playlist_maker/view_model/database_provider.dart';
import 'package:provider/provider.dart';
import '../view_model/auth_provider.dart';
import '../view_model/navigation_provider.dart';
import '../view_model/regions_provider.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RegionsProvider>().fetchRegions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RegionsProvider>();
    final auth_provider = context.watch<AuthProvider>();
    final navProvider = context.watch<NavigationProvider>();
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Billspot',
          style: TextStyle(
            color: Colors.white,
            fontSize: w * 0.07,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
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
      body: GestureDetector(
        onTap: () {
          provider.play_name_Focus.unfocus();
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1DB954), Color(0xFF0A1D12), Colors.black],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(w * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: w * 0.04,
                      vertical: h * 0.001,
                    ),
                    child: Text(
                      "Create Playlist",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: w * 0.055,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: h * 0.008),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: w * 0.04,
                      vertical: h * 0.001,
                    ),
                    child: Text(
                      "Build your Billboard chart playlist",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: w * 0.035,
                      ),
                    ),
                  ),
                  SizedBox(height: h * 0.025),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: w * 0.04,
                      vertical: h * 0.02,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1DB954), Color(0xFF0A1D12), Colors.black],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(w * 0.04),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2), // stronger border for better visibility
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          offset: const Offset(0, 4),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, // left-align all children
                      children: [
                        // Chart Date
                        Text(
                          "Chart Date",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: w * 0.035,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: h * 0.008),
                        GestureDetector(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: provider.selectedDate ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now(),
                              builder: (context, child) => Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: const ColorScheme.dark(
                                    primary: Color(0xFF1DB954),
                                    surface: Colors.black,
                                    onSurface: Colors.white,
                                  ),
                                  dialogBackgroundColor: Colors.black,
                                ),
                                child: child!,
                              ),
                            );
                            if (picked != null) provider.pickDate(picked);
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: w * 0.03,
                              vertical: w * 0.035,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12), // slightly rounded
                              border: Border.all(color: Colors.white24),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  color: Colors.white70,
                                  size: w * 0.045,
                                ),
                                SizedBox(width: w * 0.02),
                                Text(
                                  provider.selectedDate == null
                                      ? "Select date"
                                      : "${provider.selectedDate!.month}/${provider.selectedDate!.day}/${provider.selectedDate!.year}",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: w * 0.04,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: h * 0.02),

                        // Region Dropdown
                        Text(
                          "Region",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: w * 0.035,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: h * 0.008),
                        provider.isLoading
                            ? const Text(
                          "Loading regions...",
                          style: TextStyle(color: Colors.white70),
                        )
                            : provider.error != null
                            ? Text(
                          "Error: ${provider.error}",
                          style: const TextStyle(color: Colors.red),
                        )
                            : provider.regions.isEmpty
                            ? const Text(
                          "No regions found",
                          style: TextStyle(color: Colors.white70),
                        )
                            : Container(
                          padding: EdgeInsets.symmetric(horizontal: w * 0.03),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: provider.selectedRegionName,
                            dropdownColor: Colors.black,
                            hint: const Text(
                              "Select region",
                              style: TextStyle(color: Colors.white70),
                            ),
                            items: provider.regions
                                .map(
                                  (r) => DropdownMenuItem<String>(
                                value: r,
                                child: Text(
                                  r,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) provider.selectRegion(val);
                            },
                            underline: const SizedBox(),
                          ),
                        ),

                        SizedBox(height: h * 0.02),

                        // Playlist Name
                        Text(
                          "Playlist Name",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: w * 0.035,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: h * 0.008),
                        TextField(
                          controller: provider.playlist_name_cont,
                          focusNode: provider.play_name_Focus,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: w * 0.04,
                          ),
                          cursorColor: const Color(0xFF1DB954),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.12),
                            hintText: "Enter playlist name",
                            hintStyle: const TextStyle(color: Colors.white70),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        SizedBox(height: h * 0.03),
                        SizedBox(
                          width: double.infinity,
                          height: h * 0.065,
                          child: ElevatedButton(
                            onPressed: provider.isLoading ? null : () async {
                              if (provider.selectedDate == null) {
                                UiHelper.customColoredBox(context, "Please select a date");
                                return;
                              }
                              if (provider.selectedRegionName == null) {
                                UiHelper.customColoredBox(context, "Please select a region");
                                return;
                              }
                              if (auth_provider.spotifyAccessToken == null) {
                                UiHelper.customColoredBox(context, "Spotify token missing. Login with Spotify");
                                return;
                              }
                              final date = provider.selectedDate!;
                              final formattedDate = "${date.year}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}";
                              try {
                                // Start loading
                                provider.setLoading(true);

                                final success = await provider.createPlaylistAndNotify(
                                  context,
                                  provider.playlist_name_cont.text,
                                  auth_provider.spotifyAccessToken!,
                                  formattedDate,
                                  provider.selectedRegionSlug!,
                                );

                                if (success) {
                                  UiHelper.customColoredBox(context, "Playlist created successfully!");
                                } else {
                                  UiHelper.customColoredBox(context, "Failed to create playlist on Spotify.");
                                }
                              } catch (e) {
                                UiHelper.customColoredBox(context, "Error: $e");
                              } finally {
                                provider.setLoading(false);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: provider.isLoading_play
                                ? SizedBox(
                              width: w * 0.05,
                              height: w * 0.05,
                              child: const CircularProgressIndicator(
                                color: Color(0xFF1DB954),
                                strokeWidth: 2,
                              ),
                            )
                                : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.trending_up, size: w * 0.05, color: Colors.green),
                                SizedBox(width: w * 0.02),
                                const Text(
                                  "Create Playlist",
                                  style: TextStyle(color: Colors.green, fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: w * 0.04,
                      vertical: h * 0.008,
                    ),
                    child: Text(
                      "Recent Playlists",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: w * 0.05,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Consumer<DatabaseProvider>(
                      builder: (context, provider, _) {
                        return StreamBuilder<QuerySnapshot>(
                          stream: provider.getPlaylist(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return Center(child: CircularProgressIndicator());
                            }
                            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                              return Center(child: Text("No playlists found",style: TextStyle(color: Colors.green,fontSize: 20),));
                            }
                            final playlists = snapshot.data!.docs;
                            return ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: playlists.length,
                              itemBuilder: (context, index) {
                                final playlist = playlists[index].data() as Map<String, dynamic>;
                                return Padding(
                                  padding: EdgeInsets.symmetric(vertical: MediaQuery.of(context).size.height * 0.01),
                                  child: playlist_infoRow(
                                    playlistName: playlist['name'] ?? '',
                                    region: playlist['region'] ?? '',
                                    //numberOfSongs: playlist['songCount'] ?? 0,
                                    date: playlist['date'] ?? '',
                                    width: MediaQuery.of(context).size.width,
                                    height: MediaQuery.of(context).size.height,
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  )

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
