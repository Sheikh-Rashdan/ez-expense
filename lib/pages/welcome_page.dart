import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_storage_keys.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/pages/app_shell.dart';
import 'package:ez_expense/storage/shared_prefs_manager.dart';
import 'package:ez_expense/widgets/input/primary_button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  void _onStartPressed(BuildContext context) {
    SharedPrefsManager.setBool(KStorageKeys.isFirstLoadKey, false);

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (context) => AppShell()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  KPagePaddings.horizontalMargin,
                  KPagePaddings.columnSpacing,
                  KPagePaddings.horizontalMargin,
                  KPagePaddings.columnSpacing,
                ),
                child: Column(
                  children: [
                    Row(
                      spacing: KPagePaddings.columnGroupedSpacing,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.wallet_rounded,
                          color: KColors.greenPrimary2,
                        ),
                        Text(
                          "EzExpense",
                          style: KTextStyles.bold28.copyWith(
                            color: KColors.greenPrimary2,
                            height: 1.2,
                            shadows: [],
                          ),
                        ),
                      ],
                    ),
                    Text(
                      "By Sheikh Rashdan",
                      style: KTextStyles.bold10.copyWith(
                        color: context.kColors.grayText.withValues(alpha: 0.5),
                        shadows: [],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    SvgPicture.asset(
                      "assets/images/welcome/wallet_cutie.svg",
                      height: 320,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              fillOverscroll: false,
              child: Container(
                padding: const EdgeInsets.only(top: 50),
                decoration: BoxDecoration(
                  color: context.kColors.card,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.elliptical(100, 50),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: context.kColors.card.withValues(alpha: 0.5),
                      offset: const Offset(0, -15),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "Tracking Expenses?",
                      style: KTextStyles.medium22.copyWith(
                        color: KColors.greenPrimary2,
                        height: 1.2,
                      ),
                    ),
                    Text(
                      "Easy Peazy!",
                      style: KTextStyles.bold28.copyWith(
                        color: KColors.purpleSecondary2,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Lottie.asset(
                      "assets/images/welcome/receipt_lottie.json",
                      height: 120,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "Saving Money made Simple.",
                      style: KTextStyles.medium16.copyWith(
                        color: context.kColors.grayText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(20),
                      width: double.infinity,
                      child: PrimaryButton(
                        label: Text(
                          "Let's Get Started",
                          style: KTextStyles.regular22,
                        ),
                        icon: Icon(
                          Icons.arrow_right_alt_rounded,
                          size: KTextStyles.regular22.fontSize,
                        ),
                        onPressed: () => _onStartPressed(context),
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
