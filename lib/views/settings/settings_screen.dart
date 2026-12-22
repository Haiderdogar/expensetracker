import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/global_keys.dart';
import 'widgets/settings_account_section.dart';
import 'widgets/settings_ad_privacy_section.dart';
import 'widgets/settings_currency_section.dart';
import 'widgets/settings_section.dart';
import 'widgets/settings_security_section.dart';
import 'widgets/settings_theme_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: context.canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: context.pop,
              )
            : IconButton(
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => appShellScaffoldKey.currentState?.openDrawer(),
              ),
        title: const Text(AppStrings.settings),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: const [
                SettingsSection(
                  title: 'Appearance',
                  child: SettingsThemeSection(),
                ),
                SettingsSection(
                  title: 'Preferences',
                  child: SettingsCurrencySection(),
                ),
                SettingsSection(
                  title: AppStrings.security,
                  child: SettingsSecuritySection(),
                ),
                SettingsAdPrivacySection(),
                SettingsSection(
                  title: 'Account',
                  child: SettingsAccountSection(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
