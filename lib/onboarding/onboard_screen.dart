import 'package:flutter/material.dart';
import 'data.dart';
import 'render_item.dart';
import 'pagination.dart';
import 'next_button.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/login_screen.dart';

class OnboardScreen extends StatefulWidget {
  const OnboardScreen({Key? key}) : super(key: key);

  @override
  State<OnboardScreen> createState() => _OnboardScreenState();
}

class _OnboardScreenState extends State<OnboardScreen> {
  final PageController _pageController = PageController();
  double _page = 0;

  final List<Color> bgColors = [
    Color.fromARGB(255, 214, 187, 255),
    Color.fromARGB(255, 196, 250, 202),
    Color.fromARGB(255, 249, 218, 247),
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _page = _pageController.page ?? 0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    int currentPage = _page.round();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      color: bgColors[currentPage],
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            // ---------------------- Pages ---------------------------
            PageView.builder(
              controller: _pageController,
              itemCount: onboardingData.length,
              itemBuilder: (context, index) {
                return RenderItem(
                  item: onboardingData[index],
                  index: index,
                  page: _page,
                );
              },
            ),

            // ---------------------- Bottom Section ----------------------
            Positioned(
              left: 0,
              right: 0,
              bottom: 40,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Pagination(length: onboardingData.length, page: _page),

                    NextButton(
                      controller: _pageController,
                      page: _page,
                      length: onboardingData.length,
                      onFinish: () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setBool('isOnboardingDone', true);

                        if (!mounted) return;

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
