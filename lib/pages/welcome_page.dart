import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_page_paddings.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/pages/app_shell.dart';
import 'package:ez_expense/widgets/input/primary_button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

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
