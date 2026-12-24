import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'constants/app_strings.dart';
import 'roots/routes.dart';
import 'utils/snackbar_util.dart';
import 'utils/theme/app_theme.dart';
import 'utils/theme/theme_provider.dart';

void main() {
  // A failed call shows its error with a retry button instead of being
  // repeated in the background.
  runApp(ProviderScope(retry: (_, _) => null, child: const MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    title: AppStrings.appName,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.of(ref.watch(themeProvider)),
    navigatorKey: AppRoutes.navigatorKey,
    scaffoldMessengerKey: SnackbarUtil.messengerKey,
    initialRoute: AppRoutes.splash,
    onGenerateRoute: AppRoutes.generate,
    // The layouts are pixel-matched, so cap very large system font sizes.
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      // Default for the white screens; navy screens override it.
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      // The layouts are pixel-matched, so cap very large system font sizes.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: kIsWeb ? PhoneFrame(child: child!) : child!,
      ),
    ),
  );
}

/// On a wide browser window, shows the app at the Figma phone size.
class PhoneFrame extends StatelessWidget {
  final Widget child;
  const PhoneFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width <= 500) {
      // A browser has no status bar, so keep headers off the top edge.
      const top = 16.0;
      if (media.padding.top >= top) return child;
      return MediaQuery(
        data: media.copyWith(
          padding: media.padding.copyWith(top: top),
          viewPadding: media.viewPadding.copyWith(top: top),
        ),
        child: child,
      );
    }
    final size = Size(390, media.size.height.clamp(0, 844));
    // No status bar or notch to clear here, only the rounded corners.
    const insets = EdgeInsets.only(top: 20, bottom: 12);
    return ColoredBox(
      color: const Color(0xFFDDE3EA),
      child: Center(
        child: SizedBox.fromSize(
          size: size,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: MediaQuery(
              data: media.copyWith(
                size: size,
                padding: insets,
                viewPadding: insets,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
