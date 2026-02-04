import 'package:flutter/material.dart';
import 'package:playlist_maker/view/login_screen.dart';
import 'package:provider/provider.dart';
import 'ui_helper.dart';
import '../view_model/auth_provider.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    final ap = Provider.of<AuthProvider>(context);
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
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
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
                  "Create Account",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 4),
                const Text(
                  "Start creating your playlists",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: height * 0.04),
                customTextField(
                  focusnode: ap.nameFocus,
                  controller: ap.nameController,
                  hintText: "Full Name",
                  icon: Icons.person_outline,
                  width: width,
                ),
                SizedBox(height: height * 0.02),
                customTextField(
                  focusnode: ap.emailFocus,
                  controller: ap.emailController,
                  hintText: "Email",
                  icon: Icons.mail_outline,
                  width: width,
                ),
                SizedBox(height: height * 0.02),
                customTextField(
                  focusnode: ap.passwordFocus,
                  controller: ap.passwordController,
                  hintText: "Password",
                  icon: Icons.lock_outline,
                  isPassword: true,
                  width: width,
                ),
                SizedBox(height: height * 0.03),
                customButton(
                  text: "Register",
                  isLoading: ap.isLoading,
                  width: width,
                  onPressed: () async {
                    ap.emailFocus.unfocus();
                    ap.passwordFocus.unfocus();
                    ap.nameFocus.unfocus();
                    final msg = await ap.register();
                    if(msg=="✨ Registered successfully"){
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>LoginScreen()));
                    }else {
                      if (msg != null) {
                        UiHelper.customColoredBox(context, msg);
                      }
                    }
                  },
                ),
                SizedBox(height: height * 0.03),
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

                customButton(
                  text: "Sign up with Spotify",
                  isLoading: false,
                  width: width,
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/home');
                  },
                ),
                SizedBox(height: height * 0.03),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Already have an account?",
                      style: TextStyle(color: Colors.grey),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => LoginScreen()),
                      ),
                      child: const Text(
                        "Sign in",
                        style: TextStyle(
                          color: Color(0xFF1DB954),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}