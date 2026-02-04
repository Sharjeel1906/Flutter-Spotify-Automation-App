import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    final headingStyle = TextStyle(
      color: Colors.white,
      fontSize: w * 0.05,
      fontWeight: FontWeight.bold,
    );

    final subHeadingStyle = TextStyle(
      color: Colors.white70,
      fontSize: w * 0.04,
      fontWeight: FontWeight.w600,
    );

    final bodyStyle = TextStyle(
      color: Colors.white70,
      fontSize: w * 0.035,
      height: 1.4,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Help & Support",
          style: TextStyle(
            color: Colors.white,
            fontSize: w * 0.06,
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
            padding: EdgeInsets.symmetric(horizontal: w * 0.05, vertical: h * 0.02),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("About This App", style: headingStyle),
                SizedBox(height: h * 0.01),
                Text(
                  "Billspot lets you create Billboard chart playlists based on date and region. "
                      "You can connect your Spotify account to save and play playlists directly.",
                  style: bodyStyle,
                ),
                SizedBox(height: h * 0.03),

                Text("Spotify Integration", style: headingStyle),
                SizedBox(height: h * 0.01),
                Text(
                  "• You must be logged in with Spotify to create playlists.\n"
                      "• Only playlists successfully created in Spotify will be saved in the app.\n"
                      "• Spotify access tokens are used only for playlist creation and are not stored permanently.",
                  style: bodyStyle,
                ),
                SizedBox(height: h * 0.03),

                Text("App Rules & Policies", style: headingStyle),
                SizedBox(height: h * 0.01),
                Text(
                  "• Do not misuse the app or Spotify integration.\n"
                      "• Respect copyright laws when sharing playlists.\n"
                      "• Any abusive or illegal activity may result in access revocation.\n"
                      "• Your account data is managed according to privacy policies.",
                  style: bodyStyle,
                ),
                SizedBox(height: h * 0.03),

                Text("Support & Contact", style: headingStyle),
                SizedBox(height: h * 0.01),
                Text(
                  "If you encounter issues or have questions:\n\n"
                      "Email: support@billspotapp.com\n"
                      "Phone: +1 234 567 8900\n"
                      "FAQ: Visit our website for frequently asked questions.",
                  style: bodyStyle,
                ),
                SizedBox(height: h * 0.03),

                Text("Important Notes", style: headingStyle),
                SizedBox(height: h * 0.01),
                Text(
                  "• The app requires an active internet connection.\n"
                      "• Billboard charts may not be available for all dates or regions.\n"
                      "• Make sure your Spotify account is active and linked properly.",
                  style: bodyStyle,
                ),
                SizedBox(height: h * 0.05),

                Center(
                  child: Container(
                    width: double.infinity,
                    height: h * 0.065,
                    child: ElevatedButton(
                      onPressed: () {
                        // You can add contact/support email opening or navigation
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Contact support via email")),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Contact Support",
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: w * 0.045,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
