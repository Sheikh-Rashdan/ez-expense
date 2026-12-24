import 'dart:ui';

import 'package:ez_expense/constants/k_colors.dart';
import 'package:ez_expense/constants/k_storage_keys.dart';
import 'package:ez_expense/constants/k_text_styles.dart';
import 'package:ez_expense/pages/welcome_page.dart';
import 'package:ez_expense/storage/shared_prefs_manager.dart';
import 'package:ez_expense/pages/app_shell.dart';
import 'package:ez_expense/providers/category_provider.dart';
import 'package:ez_expense/providers/expense_filter_provider.dart';
import 'package:ez_expense/providers/expense_provider.dart';
import 'package:ez_expense/providers/expense_template_provider.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:ez_expense/providers/settings_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final bool isDarkMode = await SharedPrefsManager.getBool(
    KStorageKeys.isDarkModeKey,
    defaultValue:
        PlatformDispatcher.instance.platformBrightness == Brightness.dark,
  );
  final bool isFirstLoad = await SharedPrefsManager.getBool(
    KStorageKeys.isFirstLoadKey,
    defaultValue: true,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(isDarkMode: isDarkMode),
        ),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(
          create: (context) =>
              ExpenseProvider(context.read<CategoryProvider>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              ExpenseFilterProvider(context.read<ExpenseProvider>()),
        ),
        ChangeNotifierProvider(create: (_) => ExpenseTemplateProvider()),
      ],
      child: MainApp(isFirstLoad: isFirstLoad),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.isFirstLoad});

  final bool isFirstLoad;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "EzExpense",
      debugShowCheckedModeBanner: false,
      theme: buildTheme(KThemeColors.light, Brightness.light),
      darkTheme: buildTheme(KThemeColors.dark, Brightness.dark),
      themeMode: context.watch<SettingsProvider>().isDarkMode
          ? ThemeMode.dark
          : ThemeMode.light,
      builder: (context, child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(child: child!);
      },
      home: isFirstLoad ? WelcomePage() : AppShell(),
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
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (BuildContext context) {
        return const Icon(
          Icons.arrow_back_ios_new_rounded,
          shadows: [
            BoxShadow(
              color: KColors.shadow,
              blurRadius: 2,
              offset: Offset(0, 1.5),
            ),
          ],
        );
      },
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
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return KColors.whiteText;
        }
        return kThemeColor.grayText;
      }),
      trackColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return KColors.greenPrimary2;
        }
        return kThemeColor.gray;
      }),
    ),
  );
}
