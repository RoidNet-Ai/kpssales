import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/billing/billing.dart';
import '../../core/l10n/strings.dart';
import '../paywall/paywall_page.dart';
import '../../core/notifications/reminder_service.dart';
import '../../core/state/app_state.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // No handler available; ignore.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settingsTitle'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('settingsLanguage'),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: 'system',
                        label: Text(context.tr('langSystem')),
                      ),
                      ButtonSegment(
                        value: 'tr',
                        label: Text(context.tr('langTr')),
                      ),
                      ButtonSegment(
                        value: 'ar',
                        label: Text(context.tr('langAr')),
                      ),
                      ButtonSegment(
                        value: 'en',
                        label: Text(context.tr('langEn')),
                      ),
                    ],
                    selected: {ref.watch(progressProvider).localeCode},
                    onSelectionChanged: (v) =>
                        ref.read(progressProvider.notifier).setLocale(v.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: Text(context.tr('settingsShare')),
                  onTap: () {
                    // iPad needs an anchor rect for the share popover.
                    final box = context.findRenderObject() as RenderBox?;
                    final origin = box == null
                        ? null
                        : box.localToGlobal(Offset.zero) & box.size;
                    SharePlus.instance.share(
                      ShareParams(
                        text: AppConfig.playStoreUrl,
                        sharePositionOrigin: origin,
                      ),
                    );
                  },
                ),
                if (ReminderService.instance.supported) const _ReminderTile(),
                ListTile(
                  leading: const Icon(Icons.star_outline),
                  title: Text(context.tr('settingsRate')),
                  onTap: () async {
                    try {
                      final r = InAppReview.instance;
                      if (await r.isAvailable()) {
                        await r.requestReview();
                      } else {
                        await r.openStoreListing(
                          appStoreId: '',
                          microsoftStoreId: '',
                        );
                      }
                    } catch (_) {
                      // Store not available yet.
                    }
                  },
                ),
                if (ref.watch(billingProvider).configured) ...[
                  ListTile(
                    leading: const Icon(Icons.workspace_premium_outlined),
                    title: Text(
                      ref.watch(billingProvider).pro
                          ? context.tr('proActive')
                          : context.tr('proUpgrade'),
                    ),
                    onTap: ref.watch(billingProvider).pro
                        ? null
                        : () => context.push(
                            '/paywall',
                            extra: const PaywallArgs(),
                          ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.restore),
                    title: Text(context.tr('restorePurchases')),
                    onTap: () async {
                      final ok = await ref
                          .read(billingProvider.notifier)
                          .restore();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            context.tr(ok ? 'restoreOk' : 'restoreNone'),
                          ),
                        ),
                      );
                    },
                  ),
                ],
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: Text(context.tr('settingsAbout')),
                  onTap: () => context.push('/disclaimer'),
                ),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: Text(context.tr('settingsPrivacy')),
                  onTap: AppConfig.privacyUrl.isNotEmpty
                      ? () => _openUrl(AppConfig.privacyUrl)
                      : () => showDialog<void>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(ctx.tr('settingsPrivacy')),
                            content: Text(ctx.tr('settingsPrivacyBody')),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text(ctx.tr('ok')),
                              ),
                            ],
                          ),
                        ),
                ),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(context.tr('settingsTerms')),
                  onTap: () => _openUrl(AppConfig.termsOfUseUrl),
                ),
                FutureBuilder<PrivacyOptionsRequirementStatus>(
                  future: ConsentInformation.instance
                      .getPrivacyOptionsRequirementStatus(),
                  builder: (context, snap) {
                    if (snap.data != PrivacyOptionsRequirementStatus.required) {
                      return const SizedBox.shrink();
                    }
                    return ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: Text(context.tr('settingsPrivacyOptions')),
                      onTap: () => ConsentForm.showPrivacyOptionsForm((_) {}),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.code),
                  title: Text(context.tr('developedBy')),
                  subtitle: Text(context.tr('customAppPitch')),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.chat),
                      label: Text(context.tr('contactWhatsapp')),
                      onPressed: () => _openUrl(AppConfig.whatsapp),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.language),
                      label: Text(context.tr('website')),
                      onPressed: () => _openUrl(AppConfig.website),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.delete_forever,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(context.tr('settingsReset')),
              onTap: () async {
                final sure = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(ctx.tr('settingsReset')),
                    content: Text(ctx.tr('settingsResetConfirm')),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(ctx.tr('cancel')),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(ctx.tr('settingsResetYes')),
                      ),
                    ],
                  ),
                );
                if (sure == true) {
                  await ref.read(progressProvider.notifier).resetAll();
                }
              },
            ),
          ),
          const SizedBox(height: 16),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snap) => Center(
              child: Text(
                context.tr('version', {'v': snap.data?.version ?? ''}),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Switch plus time picker for the daily study reminder.
class _ReminderTile extends ConsumerStatefulWidget {
  const _ReminderTile();

  @override
  ConsumerState<_ReminderTile> createState() => _ReminderTileState();
}

class _ReminderTileState extends ConsumerState<_ReminderTile> {
  static const _kOn = 'reminder_on';
  static const _kHour = 'reminder_hour';
  static const _kMinute = 'reminder_minute';

  late bool _on;
  late TimeOfDay _time;

  @override
  void initState() {
    super.initState();
    final p = ref.read(prefsProvider);
    _on = p.getBool(_kOn) ?? false;
    _time = TimeOfDay(
      hour: p.getInt(_kHour) ?? 20,
      minute: p.getInt(_kMinute) ?? 0,
    );
  }

  Future<void> _apply() async {
    final p = ref.read(prefsProvider);
    final svc = ReminderService.instance;
    if (!_on) {
      await svc.disable();
      await p.setBool(_kOn, false);
      return;
    }
    final ok = await svc.enable(
      hour: _time.hour,
      minute: _time.minute,
      title: context.tr('reminderNotifTitle'),
      body: context.tr('reminderNotifBody'),
      channelName: context.tr('reminderChannel'),
    );
    if (!mounted) return;
    if (!ok) {
      setState(() => _on = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('reminderDenied'))));
    }
    await p.setBool(_kOn, ok);
    await p.setInt(_kHour, _time.hour);
    await p.setInt(_kMinute, _time.minute);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t == null || !mounted) return;
    setState(() => _time = t);
    final p = ref.read(prefsProvider);
    await p.setInt(_kHour, t.hour);
    await p.setInt(_kMinute, t.minute);
    if (_on) await _apply();
  }

  @override
  Widget build(BuildContext context) {
    final label = _time.format(context);
    return ListTile(
      leading: const Icon(Icons.notifications_active_outlined),
      title: Text(context.tr('reminderTitle')),
      subtitle: Text(
        _on
            ? context.tr('reminderSub', {'t': label})
            : context.tr('reminderOff'),
      ),
      onTap: _pickTime,
      trailing: Switch(
        value: _on,
        onChanged: (v) {
          setState(() => _on = v);
          _apply();
        },
      ),
    );
  }
}
