import 'package:flutter/material.dart';

import '../data/notification_settings_repository.dart';
import '../l10n/app_localizations.dart';
import '../theme/caliu_colors.dart';

/// Interruptors del compte, independents de la configuració d'ubicació (#301).
class NotificationSettingsSection extends StatefulWidget {
  const NotificationSettingsSection({
    super.key,
    required this.token,
    this.repository,
    this.onSessionExpired,
  });

  final String token;
  final NotificationSettingsRepository? repository;
  final ValueChanged<String>? onSessionExpired;

  @override
  State<NotificationSettingsSection> createState() =>
      _NotificationSettingsSectionState();
}

class _NotificationSettingsSectionState
    extends State<NotificationSettingsSection> {
  late final _httpRepository = HttpNotificationSettingsRepository();
  NotificationSettingsRepository get _repository =>
      widget.repository ?? _httpRepository;
  NotificationSettings? _settings;
  final _saving = <NotificationType>{};
  bool _loading = true;
  bool _sessionExpired = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(NotificationSettingsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.token != widget.token ||
        oldWidget.repository != widget.repository) {
      _load();
    }
  }

  Future<void> _load() async {
    final generation = ++_generation;
    final token = widget.token;
    setState(() {
      _loading = true;
      _settings = null;
      _saving.clear();
      _sessionExpired = false;
    });
    try {
      final settings = await _repository.fetch(token);
      if (!mounted || generation != _generation) return;
      setState(() {
        _settings = settings;
        _loading = false;
      });
    } on Exception catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _sessionExpired =
            error is NotificationSettingsException && error.isUnauthorized;
      });
      if (_sessionExpired) widget.onSessionExpired?.call(token);
    }
  }

  Future<void> _update(NotificationType type, bool enabled) async {
    final settings = _settings;
    if (settings == null || _sessionExpired || _saving.contains(type)) return;
    final previous = settings.enabled(type);
    final generation = _generation;
    final token = widget.token;
    setState(() {
      _settings = settings.withEnabled(type, enabled);
      _saving.add(type);
    });
    try {
      await _repository.update(token, type, enabled);
      if (!mounted || generation != _generation) return;
      setState(() => _saving.remove(type));
    } on Exception catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _settings = _settings!.withEnabled(type, previous);
        _saving.remove(type);
        _sessionExpired =
            _sessionExpired ||
            (error is NotificationSettingsException && error.isUnauthorized);
      });
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _sessionExpired
                  ? l10n.authSessionInvalid
                  : l10n.notificationSettingsSaveError,
            ),
          ),
        );
      if (_sessionExpired) widget.onSessionExpired?.call(token);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = _settings;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.notificationSettingsTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: CaliuColors.maroon,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: LinearProgressIndicator(),
            )
          else if (settings != null)
            for (final type in NotificationType.values)
              SwitchListTile.adaptive(
                key: ValueKey(type),
                contentPadding: EdgeInsets.zero,
                title: Text(switch (type) {
                  NotificationType.nearbyEvents =>
                    l10n.notificationSettingsNearbyEvents,
                  NotificationType.chatMessages =>
                    l10n.notificationSettingsChatMessages,
                  NotificationType.eventReminders =>
                    l10n.notificationSettingsEventReminders,
                }),
                value: settings.enabled(type),
                onChanged: _sessionExpired || _saving.contains(type)
                    ? null
                    : (enabled) => _update(type, enabled),
              )
          else ...[
            Text(
              _sessionExpired
                  ? l10n.authSessionInvalid
                  : l10n.notificationSettingsLoadError,
              style: const TextStyle(color: CaliuColors.red),
            ),
            if (!_sessionExpired)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.profileRetry),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
