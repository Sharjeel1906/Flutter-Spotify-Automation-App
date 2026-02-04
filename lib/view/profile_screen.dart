import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:playlist_maker/view/about_screen.dart';
import 'package:playlist_maker/view/help_screen.dart';
import 'package:playlist_maker/view/login_screen.dart';
import 'package:provider/provider.dart';
import '../view_model/auth_provider.dart';
import '../view_model/database_provider.dart';
import '../view_model/navigation_provider.dart';
import 'ui_helper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loadingSession = true;

  @override
  void initState() {
    super.initState();
    _loadSpotifySession();
  }

  Future<void> _loadSpotifySession() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.loadSpotifySessionOnStart();
    setState(() {
      _loadingSession = false;
    });
  }

  final LinearGradient cardGradient = const LinearGradient(
    colors: [Colors.black, Color(0xFF0A1D12), Color(0xFF1DB954)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  Widget build(BuildContext context) {
    if (_loadingSession) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width > 600;
    final navProvider = context.watch<NavigationProvider>();
    final databaseProvider = context.watch<DatabaseProvider>();
    final authProvider = context.watch<AuthProvider>();

    String displayName;
    String displayEmail;

    if (databaseProvider.userName.isNotEmpty) {
      displayName = databaseProvider.userName;
      displayEmail = databaseProvider.userEmail;
    } else if (authProvider.isSpotifyLoggedIn &&
        authProvider.spotifyUserName != null) {
      displayName = authProvider.spotifyUserName!;
      displayEmail = "${authProvider.spotifyUserName!.toLowerCase()}@gmail.com";
    } else {
      displayName = "Guest User";
      displayEmail = "guest@gmail.com";
    }

    String spotifyConnected =
    authProvider.isSpotifyLoggedIn ? "Connected" : "Not Connected";

    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navProvider.currentIndex,
        onTap: (index) => navProvider.onItemTapped(context, index),
        backgroundColor: Colors.black,
        selectedItemColor: const Color(0xFF1DB954),
        unselectedItemColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.category_outlined),
            label: "Regions",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Color(0xFF0A1D12), Color(0xFF1DB954)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              SizedBox(height: height * 0.08),
              Column(
                children: [
                  CircleAvatar(
                    radius: isDesktop ? 70 : 40,
                    backgroundColor: const Color(0xFF1DB954),
                    child: const Icon(
                      Icons.person,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: height * 0.01),
                  Text(
                    displayName,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: isDesktop ? 50 : 25,
                    ),
                  ),
                  Text(
                    displayEmail,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontWeight: FontWeight.w400,
                      fontSize: isDesktop ? 40 : 18,
                    ),
                  ),
                ],
              ),
              SizedBox(height: height * 0.02),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    StreamBuilder<DocumentSnapshot>(
                      stream: databaseProvider.getUserStats(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _statsCard(width, height, isDesktop, "...", "Playlist"),
                              const SizedBox(width: 10),
                              _statsCard(width, height, isDesktop, "...", "Songs"),
                              const SizedBox(width: 10),
                              _statsCard(width, height, isDesktop, "...", "Regions"),
                            ],
                          );
                        }
                        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
                        final playlistCount = data['playlistCount']?.toString() ?? "0";
                        final songCount = data['songCount']?.toString() ?? "0";
                        final regionsChosen = (data['regionsChosen'] as List<dynamic>?)?.length.toString() ?? "0";
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _statsCard(width, height, isDesktop, playlistCount, "Playlist"),
                            const SizedBox(width: 10),
                            _statsCard(width, height, isDesktop, songCount, "Songs"),
                            const SizedBox(width: 10),
                            _statsCard(width, height, isDesktop, regionsChosen, "Regions"),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: height * 0.02),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.03, vertical: height * 0.015),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: width * 0.04, vertical: height * 0.02),
                  decoration: BoxDecoration(
                    gradient: cardGradient,
                    borderRadius: BorderRadius.circular(width * 0.04),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Account Information",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: isDesktop ? width * 0.025 : width * 0.045,
                        ),
                      ),
                      SizedBox(height: height * 0.02),
                      infoRow(
                        icon: Icons.person_outline,
                        iconBg: const Color(0xFF0F3D25),
                        title: "Name",
                        value: displayName,
                        valueColor: Colors.white,
                        isDesktop: isDesktop,
                        width: width,
                      ),
                      SizedBox(height: height * 0.018),
                      infoRow(
                        icon: Icons.email_outlined,
                        iconBg: const Color(0xFF0F3D25),
                        title: "Email",
                        value: displayEmail,
                        valueColor: Colors.white,
                        isDesktop: isDesktop,
                        width: width,
                      ),
                      SizedBox(height: height * 0.018),
                      infoRow(
                        icon: Icons.music_note,
                        iconBg: const Color(0xFF0F3D25),
                        title: "Spotify Connected",
                        value: spotifyConnected,
                        valueColor: Colors.white,
                        isDesktop: isDesktop,
                        width: width,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: height * 0.025),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.03),
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => HelpSupportScreen()));
                      },
                      child: menuTile(icon: Icons.help_outline, title: "Help & Support", width: width),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => AboutScreen()));
                      },
                      child: menuTile(icon: Icons.info_outline, title: "About", width: width),
                    ),
                  ],
                ),
              ),
              SizedBox(height: height * 0.025),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.03),
                child: SizedBox(
                  width: double.infinity,
                  height: height * 0.08,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (authProvider.isSpotifyLoggedIn) {
                        await authProvider.logout();
                        UiHelper.customColoredBox(context, "Logged out from Spotify");
                        Navigator.push(context, MaterialPageRoute(builder: (_) => LoginScreen()));
                      } else {
                        String result = await authProvider.loginWithSpotify();
                        UiHelper.customColoredBox(context, result);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(width * 0.05),
                        side: const BorderSide(color: Colors.black, width: 1),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          authProvider.isSpotifyLoggedIn ? Icons.logout : Icons.login,
                          color: Colors.black,
                          size: width * 0.055,
                        ),
                        SizedBox(width: width * 0.02),
                        Text(
                          authProvider.isSpotifyLoggedIn ? "Logout" : "Login With Spotify",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: width * 0.04,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: height * 0.025),
              Text(
                "Version 1.0.0",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: width * 0.032,
                ),
              ),
              SizedBox(height: height * 0.04),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statsCard(double width, double height, bool isDesktop, String count, String title) {
    return Container(
      height: height * 0.1,
      width: width * 0.3,
      decoration: BoxDecoration(
        gradient: cardGradient,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade800, width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: isDesktop ? 35 : 25,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: isDesktop ? 25 : 14,
              fontWeight: FontWeight.w400,
              color: Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }
}
