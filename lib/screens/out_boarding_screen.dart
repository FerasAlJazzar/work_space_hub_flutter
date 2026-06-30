import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:work_space_hub/core/localization/app_languages.dart';
import 'package:work_space_hub/providers/language_provider.dart';
import '../models/out_boarding_page_model.dart';
import '../widgets/out_boarding/out_boarding_page_widget.dart';

class OutBoardingScreen extends StatefulWidget {
  const OutBoardingScreen({super.key});

  @override
  State<OutBoardingScreen> createState() => _OutBoardingScreenState();
}

class _OutBoardingScreenState extends State<OutBoardingScreen> {
  int _currentPage = 0;
  late PageController _pageController;

  List<OutBoardingPageModel> get _outBoardingPages => [
    OutBoardingPageModel(
      title: context.tr('out_boarding_title_1'),
      subtitle: context.tr('out_boarding_subtitle_1'),
      image: 'images/out_boarding/imageOne.png',
    ),
    OutBoardingPageModel(
      title: context.tr('out_boarding_title_2'),
      subtitle: context.tr('out_boarding_subtitle_2'),
      image: 'images/out_boarding/imageTwo.png',
    ),
    OutBoardingPageModel(
      title: context.tr('out_boarding_title_3'),
      subtitle: context.tr('out_boarding_subtitle_3'),
      image: 'images/out_boarding/imageThird.png',
    ),
    OutBoardingPageModel(
      title: context.tr('out_boarding_title_4'),
      subtitle: context.tr('out_boarding_subtitle_4'),
      image: 'images/out_boarding/imageForth.png',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAr = Provider.of<LanguageProvider>(context).isArabic;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: isAr ? Alignment.topLeft : Alignment.topRight,
              child: TextButton(
                onPressed: () =>
                    _pageController.jumpToPage(_outBoardingPages.length - 1),
                child: Text(
                  _currentPage == (_outBoardingPages.length - 1)
                      ? ''
                      : context.tr('skip'),
                  style: TextStyle(
                    color: theme.hintColor,
                    fontWeight: FontWeight.bold,
                    fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
                  ),
                ),
              ),
            ),

            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (value) => setState(() => _currentPage = value),
                itemCount: _outBoardingPages.length,
                itemBuilder: (context, index) {
                  return OutBoardingPage(
                    title: _outBoardingPages[index].title,
                    subtitle: _outBoardingPages[index].subtitle,
                    image: _outBoardingPages[index].image,
                  );
                },
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _outBoardingPages.length,
                (index) => _buildIndicator(index, context),
              ),
            ),

            const SizedBox(height: 50),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: AnimatedCrossFade(
                duration: const Duration(milliseconds: 300),
                crossFadeState: _currentPage == (_outBoardingPages.length - 1)
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                firstChild: _buildActionButton(
                  context: context,
                  text: context.tr('next'),
                  isAr: isAr,
                  onPressed: () => _pageController.nextPage(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  ),
                ),
                secondChild: _buildActionButton(
                  context: context,
                  text: context.tr('get_started'),
                  isAr: isAr,
                  onPressed: () => Navigator.pushReplacementNamed(
                    context,
                    '/login_register_screen',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicator(int index, BuildContext context) {
    final theme = Theme.of(context);
    bool isSelected = _currentPage == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: isSelected ? 24 : 8,
      decoration: BoxDecoration(
        color: isSelected ? theme.primaryColor : theme.dividerColor,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String text,
    required bool isAr,
    required VoidCallback onPressed,
  }) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: theme.primaryColor.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          elevation: 0,
          shape: const StadiumBorder(),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: isAr ? 'tajawal' : 'avenir-heavy',
          ),
        ),
      ),
    );
  }
}
