import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/pages/app_shell.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_filter_provider.dart';
import 'package:ez_expense/providers/expense_provider.dart';
import 'package:ez_expense/providers/expense_template_provider.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  late final ExpenseProvider expenseProvider;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(
          create: (_) {
            expenseProvider = ExpenseProvider();
            return expenseProvider;
          },
        ),
        ChangeNotifierProvider(
          create: (_) => ExpenseFilterProvider(expenseProvider),
        ),
        ChangeNotifierProvider(create: (_) => ExpenseTemplateProvider()),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Ez Expense",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: KColors.seedColor),
        scaffoldBackgroundColor: KColors.scaffoldLight,
        textTheme: Typography.material2021().white.apply(
          fontFamily: KTextStyles.fontFamily,
          bodyColor: KColors.whiteText,
          displayColor: KColors.whiteText,
        ),
        iconTheme: IconThemeData(color: KColors.whiteText),
        primaryIconTheme: IconThemeData(color: KColors.whiteText),
        pageTransitionsTheme: PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
        appBarTheme: AppBarTheme(
          leadingWidth: 70,
          backgroundColor: KColors.greenPrimary2,
          foregroundColor: KColors.whiteText,
          titleTextStyle: KTextStyles.medium28.copyWith(
            shadows: [
              Shadow(
                offset: Offset(0, 1.5),
                blurRadius: 2,
                color: KColors.shadow,
              ),
            ],
          ),
          centerTitle: true,
        ),
        tooltipTheme: TooltipThemeData(
          textStyle: KTextStyles.bold12.copyWith(color: KColors.whiteText),
          decoration: ShapeDecoration(
            color: KColors.yellowSecondary2.withValues(alpha: 0.75),
            shape: StadiumBorder(),
          ),
          constraints: BoxConstraints(maxWidth: 240),
        ),
        checkboxTheme: CheckboxThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(4),
          ),
          side: BorderSide(color: KColors.whiteText),
        ),
        sliderTheme: SliderThemeData(
          trackHeight: 6,
          disabledActiveTrackColor: KColors.orangePrimary3,
          disabledInactiveTrackColor: KColors.orangePrimary3,
          disabledThumbColor: KColors.orangePrimary3,
        ),
        datePickerTheme: DatePickerThemeData(
          backgroundColor: KColors.cardLight,
          todayBorder: BorderSide.none,
          todayForegroundColor: WidgetStateProperty.resolveWith<Color?>((
            states,
          ) {
            if (states.contains(WidgetState.selected)) {
              return KColors.whiteText;
            }
            return KColors.grayTextLight;
          }),
          todayBackgroundColor: WidgetStateProperty.resolveWith<Color?>((
            states,
          ) {
            if (states.contains(WidgetState.selected)) {
              return KColors.orangePrimary2;
            }
            return null;
          }),
          dayBackgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.selected)) {
              return KColors.orangePrimary2;
            }
            return null;
          }),
          dayForegroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.selected)) {
              return KColors.whiteText;
            }
            if (states.contains(WidgetState.disabled)) {
              return KColors.grayLight;
            }
            return KColors.grayTextLight;
          }),
          yearBackgroundColor: WidgetStateProperty.resolveWith<Color?>((
            states,
          ) {
            if (states.contains(WidgetState.selected)) {
              return KColors.orangePrimary2;
            }
            return null;
          }),
        ),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: KColors.shadow,
          selectionHandleColor: KColors.greenPrimary2,
          selectionColor: KColors.shadow,
        ),
      ),
      builder: (context, child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(child: child!);
      },
      home: AppShell(),
    );
  }
}

ThemeData buildTheme(KThemeColors kThemeColor, Brightness brightness) {
  return ThemeData(
    extensions: [kThemeColor],
    colorScheme: ColorScheme.fromSeed(
      seedColor: KColors.seedColor,
      brightness: brightness,
    ),
    scaffoldBackgroundColor: kThemeColor.scaffold,
    textTheme: Typography.material2021().white.apply(
      fontFamily: KTextStyles.fontFamily,
      bodyColor: KColors.whiteText,
      displayColor: KColors.whiteText,
    ),
    iconTheme: IconThemeData(color: KColors.whiteText),
    primaryIconTheme: IconThemeData(color: KColors.whiteText),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      leadingWidth: 70,
      backgroundColor: KColors.greenPrimary2,
      foregroundColor: KColors.whiteText,
      titleTextStyle: KTextStyles.medium28.copyWith(
        shadows: [
          Shadow(offset: Offset(0, 1.5), blurRadius: 2, color: KColors.shadow),
        ],
      ),
      centerTitle: true,
    ),
    tooltipTheme: TooltipThemeData(
      textStyle: KTextStyles.bold12.copyWith(color: KColors.whiteText),
      decoration: ShapeDecoration(
        color: KColors.yellowSecondary2.withValues(alpha: 0.75),
        shape: StadiumBorder(),
      ),
      constraints: BoxConstraints(maxWidth: 240),
    ),
    checkboxTheme: CheckboxThemeData(
      checkColor: WidgetStatePropertyAll(KColors.whiteText),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(4),
      ),
      side: BorderSide(color: KColors.whiteText),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 6,
      disabledActiveTrackColor: KColors.orangePrimary3,
      disabledInactiveTrackColor: KColors.orangePrimary3,
      disabledThumbColor: KColors.orangePrimary3,
      valueIndicatorTextStyle: KTextStyles.medium12.copyWith(
        color: KColors.whiteText,
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: kThemeColor.card,
      todayBorder: BorderSide.none,
      todayForegroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return KColors.whiteText;
        }
        return kThemeColor.grayText;
      }),
      todayBackgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return KColors.orangePrimary2;
        }
        return null;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return KColors.orangePrimary2;
        }
        return null;
      }),
      dayForegroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return KColors.whiteText;
        }
        if (states.contains(WidgetState.disabled)) {
          return kThemeColor.gray;
        }
        return kThemeColor.grayText;
      }),
      yearBackgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return KColors.orangePrimary2;
        }
        return null;
      }),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: KColors.shadow,
      selectionHandleColor: KColors.greenPrimary2,
      selectionColor: KColors.shadow,
    ),
  );
}
