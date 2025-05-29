import 'package:biogo/login_page.dart';
import 'package:biogo/sign_up_page.dart';
import 'package:biogo/tags.dart';
import 'package:biogo/widgets/toggle_navigation.dart';
import 'package:flutter/material.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;

  void toggleAuthMode() {
    setState(() {
      isLogin = !isLogin;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(color: Colors.white),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Image.asset('public/blob.png'),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          const SizedBox(height: 64),
                          Hero(
                            tag: Tags.logo,
                            child: Image.asset(
                              'public/BioGoLogo.png',
                              width: 200,
                              height: 200,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Hero(
                            tag: Tags.logSign,
                            child: Column(
                              children: [
                                ToggleNavigation(
                                  labels: ['Log In', 'Sign Up'],
                                  selectedIndex: isLogin ? 0 : 1,
                                  onIndexChanged: (index) {
                                    setState(() {
                                      isLogin = index == 0;
                                    });
                                  },
                                  darkMode: false,
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 150),
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: child,
                                );
                              },
                              child: isLogin
                                  ? const LoginPage(key: ValueKey('Login'))
                                  : const SignUpPage(key: ValueKey('SignUp')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
