import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    final sectionTitleStyle = TextStyle(
      fontSize: w * 0.05,
      fontWeight: FontWeight.bold,
      color: Colors.white,
    );

    final sectionContentStyle = TextStyle(
      fontSize: w * 0.04,
      color: Colors.white70,
      height: 1.5,
    );

    Widget section(String title, String content) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: h * 0.015),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: sectionTitleStyle),
            SizedBox(height: h * 0.008),
            Text(content, style: sectionContentStyle),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "About Us",
          style: TextStyle(
            color: Colors.white,
            fontSize: w * 0.07,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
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
            padding: EdgeInsets.symmetric(horizontal: w * 0.05, vertical: h * 0.03),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // App Overview
                Text(
                  "Billspot",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: w * 0.07,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: h * 0.015),
                Text(
                  "Billspot allows you to create Billboard chart playlists for any date and region, "
                      "connect directly with Spotify, and save playlists to Firebase.",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: w * 0.045,
                    height: 1.5,
                  ),
                ),

                SizedBox(height: h * 0.03),

                // Features Section
                section(
                    "Features",
                    "• View top songs for each region.\n"
                        "• Create custom playlists for any date.\n"
                        "• Directly add songs to your Spotify account.\n"
                        "• Save playlists to Firebase to track your history.\n"
                        "• Fully responsive UI for all screen sizes.\n"
                        "• Dark-themed aesthetic matching Spotify green gradient."
                ),

                // Spotify Integration Rules
                section(
                    "Spotify Integration",
                    "• Requires Spotify login to create playlists.\n"
                        "• Access token is securely used from your account.\n"
                        "• Only creates playlists if Spotify creation succeeds.\n"
                        "• Handles errors gracefully and notifies users.\n"
                        "• Playlist names and songs follow Spotify API rules."
                ),

                // Date & Region Selection
                section(
                    "Date & Region Selection",
                    "• Pick any date to fetch Billboard charts.\n"
                        "• Select from available regions worldwide.\n"
                        "• Regions use official Billboard slugs for accurate data.\n"
                        "• Dropdown is responsive and intuitive."
                ),

                // Playlist Creation
                section(
                    "Playlist Creation",
                    "• Create playlists directly in Spotify.\n"
                        "• Automatically adds top songs for the selected date and region.\n"
                        "• Saved playlists show up in Recent Playlists section.\n"
                        "• Playlist sync with Firebase ensures you never lose data."
                ),

                // Authentication
                section(
                    "Authentication",
                    "• Supports anonymous and authenticated users.\n"
                        "• Spotify login required for playlist creation.\n"
                        "• Firebase authentication for secure data storage."
                ),

                // Policies & Guidelines
                section(
                    "Policies & Guidelines",
                    "• Do not share your Spotify credentials.\n"
                        "• Follow Billboard and Spotify terms of service.\n"
                        "• Data collected is limited to playlists and usage history.\n"
                        "• Respect copyright laws when sharing playlists."
                ),

                SizedBox(height: h * 0.03),

                Center(
                  child: Text(
                    "Enjoy creating your Billboard playlists with Billspot!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: w * 0.045,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(height: h * 0.05),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
