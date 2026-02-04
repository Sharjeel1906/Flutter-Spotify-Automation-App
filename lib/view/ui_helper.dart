import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class UiHelper {
  static customColoredBox(BuildContext context, String text) {
    return showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent, // make background gradient visible
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0A1D12), Colors.black],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 15,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.info_outline,
                color: Colors.white,
                size: 50,
              ),
              const SizedBox(height: 15),
              Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Color(0xFF6D7CF4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 30, vertical: 12),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "OK",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget customTextField({
  required TextEditingController controller,
  required String hintText,
  required IconData icon,
  bool isPassword = false,
  required double width,
  required focusnode,
}) {
  return TextField(
    controller: controller,
    obscureText: isPassword,
    focusNode: focusnode,
    cursorColor: Colors.grey.shade600,
    keyboardType:
    isPassword ? TextInputType.visiblePassword : TextInputType.emailAddress,
    decoration: InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: Colors.grey.shade600),
      prefixIcon: Icon(icon, size: width * 0.06, color: Colors.grey.shade600),
      filled: true,
      fillColor: Colors.white.withOpacity(0.9), // dark transparent background
      contentPadding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: width * 0.045,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(width * 0.04),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(width * 0.04),
        borderSide: const BorderSide(color: Color(0xFF1DB954), width: 1.5),
      ),
    ),
    style: TextStyle(
      fontSize: width * 0.04,
      color: Colors.grey.shade600,
      fontWeight: FontWeight.w400,
    ),
  );
}

Widget customButton({
  required String text,
  required VoidCallback? onPressed,
  required bool isLoading,
  required double width,
}) {
  return SizedBox(
    width: double.infinity,
    height: width * 0.14,
    child: ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(width * 0.04),
        ),
        elevation: 0,
      ),
      child: isLoading
          ? const Center(
        child: CircularProgressIndicator(color: Colors.white),
      )
          : Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black,        // top-left dark
              Color(0xFF0F3D25),   // middle dark green
              Color(0xFF1DB954),   // bottom-right green
            ],
            stops: [0.0, 0.7, 1.0],
          ),
          borderRadius: BorderRadius.circular(width * 0.04),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: width * 0.05,
            ),
          ),
        ),
      ),
    ),
  );
}

Widget infoRow({
  required IconData icon,
  required Color iconBg,
  required String title,
  required String value,
  required Color valueColor,
  required bool isDesktop,
  required double width,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: width * 0.11,
        height: width * 0.11,
        constraints: const BoxConstraints(
          maxWidth: 48,
          maxHeight: 48,
        ),
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(width * 0.03),
        ),
        child: Icon(
          icon,
          color: Colors.grey.shade300,
          size: width * 0.05,
        ),
      ),
      SizedBox(width: width * 0.04),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: isDesktop ? width * 0.018 : width * 0.032,
              ),
            ),
            SizedBox(height: width * 0.008),
            Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: valueColor,
                fontWeight: FontWeight.w600,
                fontSize: isDesktop ? width * 0.022 : width * 0.038,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
Widget menuTile({
  required IconData icon,
  required String title,
  required double width,
}) {
  return Container(
    padding: EdgeInsets.symmetric(
      vertical: width * 0.04,
      horizontal: width * 0.04,
    ),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [
          Colors.black,
          Color(0xFF0A1D12),
          Color(0xFF1DB954),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(width * 0.04),
      border: Border.all(
        color: Colors.white.withOpacity(0.05),
      ),
    ),
    child: Row(
      children: [
        Icon(
          icon,
          color: Colors.grey.shade400,
          size: width * 0.055,
        ),
        SizedBox(width: width * 0.04),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: width * 0.04,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Icon(
          Icons.chevron_right,
          color: Colors.grey.shade600,
          size: width * 0.06,
        ),
      ],
    ),
  );
}

Widget playlist_infoRow({
  required String playlistName,
  required String region,
  //required int numberOfSongs,
  required String date,
  required double width,
  required double height,
}) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.symmetric(horizontal: width * 0.02, vertical: height * 0.01),
    decoration: BoxDecoration(
      gradient:  LinearGradient(
        colors: [Color(0xFF1DB954), Color(0xFF0A1D12), Colors.black],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(width * 0.04),
      border: Border.all(color: Colors.white.withOpacity(0.05)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Music Icon
        Container(
          width: width * 0.12,
          height: width * 0.12,
          decoration: BoxDecoration(
            color: const Color(0xFF0F3D25), // updated background color
            borderRadius: BorderRadius.circular(width * 0.03),
          ),
          child: Icon(
            Icons.music_note, // music icon
            color: Colors.white,
            size: width * 0.06,
          ),
        ),

        SizedBox(width: width * 0.04),

        // Playlist Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Playlist Name
              Text(
                playlistName,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: width * 0.045,
                ),
              ),

              SizedBox(height: width * 0.01),

              // Country, number of songs, date
              Row(
                children: [
                  Text(
                    region,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: width * 0.032,
                    ),
                  ),
                  SizedBox(width: width * 0.02),
                  // Text(
                  //   "$numberOfSongs songs,",
                  //   style: TextStyle(
                  //     color: Colors.white70,
                  //     fontSize: width * 0.032,
                  //   ),
                  // ),
                  SizedBox(width: width * 0.02),
                  Text(
                    date,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: width * 0.032,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
