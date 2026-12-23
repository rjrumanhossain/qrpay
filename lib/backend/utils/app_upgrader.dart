import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:upgrader/upgrader.dart';

import '../../language/language_controller.dart';
import '../../language/strings.dart';

String _tr(String key) {
  if (Get.isRegistered<LanguageController>()) {
    return Get.find<LanguageController>().getTranslation(key);
  }
  return key;
}

/// Centralized force-update configuration built on top of the `upgrader`
/// package.
///
/// Behaviour (per SQA requirement): whenever a NEWER version is available on
/// the Play Store / App Store, the user is forced to update. The dialog cannot
/// be dismissed and there is no "Later" / "Ignore" option — the only action is
/// "Update Now", which opens the store.
///
/// `upgrader` automatically resolves the current build version via
/// package_info and the latest store version via the Play Store / iTunes
/// lookup, so no extra backend field is required.
class AppUpgrader {
  AppUpgrader._();

  /// Shared [Upgrader] instance. Kept as a single instance so the store
  /// lookup is not repeated on every rebuild.
  static final Upgrader instance = Upgrader(
    // Re-prompt on every launch until the user actually updates.
    durationUntilAlertAgain: const Duration(seconds: 1),
    // Set to true temporarily while testing to see the version comparison log.
    debugLogging: false,
    messages: _UpgraderMessages(),
  );

  /// Wraps [child] so a blocking update dialog appears on top of it whenever a
  /// newer store version exists.
  static Widget wrap({required Widget child}) {
    return UpgradeAlert(
      upgrader: instance,
      // Force update -> hide the escape hatches.
      showIgnore: false,
      showLater: false,
      showReleaseNotes: false,
      barrierDismissible: false,
      child: child,
    );
  }
}

/// Custom copy for the force-update dialog. Falls back to the package default
/// for anything not overridden here.
class _UpgraderMessages extends UpgraderMessages {
  @override
  String get title => _tr(Strings.updateAvailable);

  @override
  String get body => _tr(Strings.aNewVersionAvailable);

  @override
  String get buttonTitleUpdate => _tr(Strings.updateNow);

  // Not shown (showLater/showIgnore are false) but overridden defensively.
  @override
  String get buttonTitleIgnore => '';

  @override
  String get buttonTitleLater => '';
}
