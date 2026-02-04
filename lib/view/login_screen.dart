import 'package:flutter/material.dart';
import 'package:playlist_maker/view/register_screen.dart';
import 'package:playlist_maker/view/home_screen.dart';
import 'package:provider/provider.dart';
import '../view_model/database_provider.dart';
import 'ui_helper.dart';
import '../view_model/auth_provider.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    bool isDesktop = width > 600;
    final ap = Provider.of<AuthProvider>(context, listen: false); // listen false
    final dp = Provider.of<DatabaseProvider>(context, listen: false); // listen false

    WidgetsBinding.instance.addPostFrameCallback((_) {});
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black,
              Color(0xFF0A1D12),
              Color(0xFF1DB954),
            ],
            stops: [0.0, 0.7, 1.0],
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? width * 0.2 : width * 0.06,
            vertical: height * 0.1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFF1DB954),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: const Icon(
                  Icons.music_note,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              SizedBox(height: height * 0.02),
              const Text(
                "Welcome Back",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Sign in to continue",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              SizedBox(height: height * 0.04),

              // Email TextField
              customTextField(
                focusnode: ap.emailFocus,
                controller: ap.emailController,
                hintText: "Email",
                icon: Icons.mail_outline,
                width: width,
              ),
              SizedBox(height: height * 0.02),

              // Password TextField
              customTextField(
                focusnode: ap.passwordFocus,
                controller: ap.passwordController,
                hintText: "Password",
                icon: Icons.lock_outline,
                isPassword: true,
                width: width,
              ),
              SizedBox(height: height * 0.03),

              // Login Button with Consumer for isLoading
              Consumer<AuthProvider>(
                builder: (context, ap, _) {
                  return customButton(
                    text: "Login",
                    isLoading: ap.isLoading,
                    width: width,
                    onPressed: () async {
                      ap.emailFocus.unfocus();
                      ap.passwordFocus.unfocus();
                      final msg = await ap.login(dp);
                      if (msg != null) {
                        // If login was successful (messages starting with "✨"), go to HomeScreen
                        if (msg.startsWith("✨")) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HomeScreen(),
                            ),
                          );
                        } else {
                          // Otherwise, show the message (error/info)
                          UiHelper.customColoredBox(context, msg);
                        }
                      }
                    },
                  );
                },
              ),

              SizedBox(height: height * 0.03),

              // OR Divider
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.grey.shade700)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text("or", style: TextStyle(color: Colors.grey)),
                  ),
                  Expanded(child: Divider(color: Colors.grey.shade700)),
                ],
              ),

              SizedBox(height: height * 0.03),

              // Spotify Button
              customButton(
                text: "Continue with Spotify",
                isLoading: false,
                width: width,
                onPressed: () async{
                  final msg = await ap.loginWithSpotify();
                  if (msg.isNotEmpty) {
                    // On successful Spotify login (message starts with "✨"), navigate to HomeScreen
                    if (msg.startsWith("✨")) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomeScreen(),
                        ),
                      );
                    } else {
                      // Optionally show error message
                      UiHelper.customColoredBox(context, msg);
                    }
                  }
                },
              ),
              SizedBox(height: height * 0.03),
              // Sign Up Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Don't have an account?",
                    style: TextStyle(color: Colors.grey),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RegisterScreen(),
                      ),
                    ),
                    child: const Text(
                      "Sign up",
                      style: TextStyle(
                        color: Color(0xFF1DB954),
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
