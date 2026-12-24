import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../roots/routes.dart';
import 'snackbar_util.dart';

/// What providers need to talk to the customer without a screen's context.
NavigatorState get appNavigator => AppRoutes.navigatorKey.currentState!;
BuildContext get appContext => appNavigator.context;

void toast(String message) {
  SnackbarUtil.messengerKey.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

void hideKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

Future<void> copyText(String value) async {
  await Clipboard.setData(ClipboardData(text: value));
  toast('$value copied');
}

/// Runs an API call, showing its failure. Returns false when it failed.
Future<bool> guard(Ref ref, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    if (ref.mounted) toast('$e');
    return false;
  }
}
