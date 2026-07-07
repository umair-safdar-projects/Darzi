import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:darzis/core/routes/app_routes.dart';
import 'package:darzis/data/providers/local_storage_service.dart';
import 'package:darzis/l10n/app_strings.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _backgroundGradient = LinearGradient(
    colors: [Color(0xFF0D1B2A), Color(0xFF070F18)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const _titleColor = Color(0xFF0F172A);
  static const _bodyColor = Color(0xFF64748B);
  static const _handleColor = Color(0xFFE2E8F0);

  static const _assetPaths = [
    'assets/images/image1.png',
    'assets/images/image2.png',
    'assets/images/image3.png',
    'assets/images/image4.png',
  ];

  final _pageController = PageController();
  int _page = 0;

  List<_OnboardingPageData> get _pages => [
        _OnboardingPageData(
          imageAsset: _assetPaths[0],
          title: S.guideWelcomeTitle.tr,
          body: S.guideWelcomeSub.tr,
        ),
        _OnboardingPageData(
          imageAsset: _assetPaths[1],
          title: S.guideOrderTitle.tr,
          body: S.guideOrderSub.tr,
        ),
        _OnboardingPageData(
          imageAsset: _assetPaths[2],
          title: S.guideStatusTitle.tr,
          body: S.guideStatusSub.tr,
        ),
        _OnboardingPageData(
          imageAsset: _assetPaths[3],
          title: S.guideCustomersTitle.tr,
          body: S.guideCustomersSub.tr,
        ),
      ];

  Future<void> _finish() async {
    await Get.find<LocalStorageService>().markOnboardingSeen();
    Get.offAllNamed(AppRoutes.MAIN_LAYOUT);
  }

  void _onNext() {
    if (_page == _pages.length - 1) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _pages[_page];
    final isLast = _page == _pages.length - 1;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.25;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: _backgroundGradient),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (index) => setState(() => _page = index),
                    itemBuilder: (context, index) {
                      return Image.asset(
                        _pages[index].imageAsset,
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                      );
                    },
                  ),
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: TextButton(
                        onPressed: _finish,
                        child: Text(
                          S.guideSkipBtn.tr,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: sheetHeight,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(
                            color: _handleColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 320),
                          switchInCurve: Curves.easeInOutCubic,
                          switchOutCurve: Curves.easeInOutCubic,
                          child: SingleChildScrollView(
                            key: ValueKey(_page),
                            physics: const ClampingScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  current.title,
                                  style: const TextStyle(
                                    color: _titleColor,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  current.body,
                                  style: const TextStyle(
                                    color: _bodyColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(28, 8, 28, 12 + bottomInset),
                      child: _PremiumDock(
                        pageCount: _pages.length,
                        currentPage: _page,
                        isLast: isLast,
                        nextLabel: isLast ? S.guideStartBtn.tr : S.guideNextBtn.tr,
                        onNext: _onNext,
                      ),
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

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.imageAsset,
    required this.title,
    required this.body,
  });

  final String imageAsset;
  final String title;
  final String body;
}

class _PremiumDock extends StatelessWidget {
  const _PremiumDock({
    required this.pageCount,
    required this.currentPage,
    required this.isLast,
    required this.nextLabel,
    required this.onNext,
  });

  static const _navColor = Color(0xFF0F172A);
  static const _inactiveDotColor = Color(0xFFCBD5E1);

  final int pageCount;
  final int currentPage;
  final bool isLast;
  final String nextLabel;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Row(
            children: List.generate(
              pageCount,
              (index) {
                final active = index == currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeInOutCubic,
                  width: active ? 28 : 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                    color: active ? _navColor : _inactiveDotColor,
                    borderRadius: BorderRadius.circular(active ? 8 : 4),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          onPressed: onNext,
          style: ElevatedButton.styleFrom(
            backgroundColor: _navColor,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(120, 46),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                nextLabel,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              if (!isLast) ...[
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
