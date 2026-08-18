import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/storage/secure_store.dart';
import '../core/utils/json_utils.dart';
import '../data/whileaway_api.dart';

enum AppStatus { launching, signedOut, locked, signedIn, offline }

class AppController extends ChangeNotifier {
  AppController({SecureStore store = const SecureStore()}) : _store = store {
    client = ApiClient(
      tokenProvider: _store.readToken,
      onUnauthorized: _handleUnauthorized,
    );
    api = WhileAwayApi(client);
  }

  final SecureStore _store;
  final LocalAuthentication _localAuth = LocalAuthentication();
  late final ApiClient client;
  late final WhileAwayApi api;

  AppStatus status = AppStatus.launching;
  Map<String, dynamic> bootstrapData = <String, dynamic>{};
  Map<String, dynamic>? pendingCall;
  String? lastError;
  String? recoveryCodeToShow;
  int realtimeCursor = 0;
  Timer? _pollTimer;
  DateTime? _backgroundedAt;
  int autoLockDelaySeconds = 0;
  final String clientId = _makeClientId();

  bool get isSignedIn => status == AppStatus.signedIn || status == AppStatus.locked;
  Map<String, dynamic> get user => asMap(bootstrapData['user']);
  Map<String, dynamic> get partner => asMap(bootstrapData['partner']);
  Map<String, dynamic> get space => asMap(bootstrapData['space']);
  Map<String, dynamic> get access => asMap(bootstrapData['access']);
  Map<String, dynamic> get streak => asMap(bootstrapData['streak']);
  Map<String, dynamic> get anniversary => asMap(bootstrapData['anniversary']);

  Future<void> initialize() async {
    status = AppStatus.launching;
    lastError = null;
    notifyListeners();

    autoLockDelaySeconds = await _store.readLockDelaySeconds();
    final token = await _store.readToken();
    if (token == null || token.isEmpty) {
      status = AppStatus.signedOut;
      notifyListeners();
      return;
    }

    try {
      bootstrapData = await api.bootstrap();
      await _cacheBootstrap();
      pendingCall = bootstrapData['pendingCall'] == null
          ? null
          : asMap(bootstrapData['pendingCall']);
      if (await _store.isLockEnabled()) {
        status = AppStatus.locked;
      } else {
        status = AppStatus.signedIn;
        startRealtime();
      }
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _store.clearToken();
        await _store.clearBootstrapCache();
        status = AppStatus.signedOut;
      } else if (e.statusCode == 0) {
        status = AppStatus.offline;
        lastError = e.message;
      } else {
        status = AppStatus.signedOut;
        lastError = e.message;
      }
    }
    notifyListeners();
  }

  Future<void> refreshBootstrap() async {
    try {
      bootstrapData = await api.bootstrap();
      await _cacheBootstrap();
      pendingCall = bootstrapData['pendingCall'] == null
          ? null
          : asMap(bootstrapData['pendingCall']);
      lastError = null;
      notifyListeners();
    } on ApiException catch (e) {
      lastError = e.message;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> login(String username, String password) async {
    final result = await api.login(
      username: username,
      password: password,
      device: {'id': clientId, 'platform': _platform(), 'label': 'WhileAway Flutter'},
    );
    await _acceptAuthResult(result, showRecoveryCode: false);
  }

  Future<void> register({
    required String username,
    required String displayName,
    required String password,
    required bool acceptTerms,
    String? timezone,
  }) async {
    final result = await api.register(
      username: username,
      displayName: displayName,
      password: password,
      acceptTerms: acceptTerms,
      timezone: timezone,
      device: {'id': clientId, 'platform': _platform(), 'label': 'WhileAway Flutter'},
    );
    await _acceptAuthResult(result, showRecoveryCode: true);
  }

  Future<void> joinWithInvite({
    required String inviteCode,
    required String username,
    required String displayName,
    required String password,
    required bool acceptTerms,
    String? timezone,
  }) async {
    final result = await api.registerWithInvite(
      inviteCode: inviteCode,
      username: username,
      displayName: displayName,
      password: password,
      acceptTerms: acceptTerms,
      timezone: timezone,
      device: {'id': clientId, 'platform': _platform(), 'label': 'WhileAway Flutter'},
    );
    await _acceptAuthResult(result, showRecoveryCode: true);
  }

  Future<void> resetPassword({
    required String username,
    required String recoveryCode,
    required String newPassword,
  }) async {
    final result = await api.recoveryReset(
      username: username,
      recoveryCode: recoveryCode,
      newPassword: newPassword,
    );
    recoveryCodeToShow = text(result['recoveryCode']);
    await _store.clearToken();
    await _store.clearBootstrapCache();
    bootstrapData = <String, dynamic>{};
    status = AppStatus.signedOut;
    notifyListeners();
  }

  Future<void> _acceptAuthResult(
    Map<String, dynamic> result, {
    required bool showRecoveryCode,
  }) async {
    final session = asMap(result['session']);
    final token = text(session['token']);
    if (token.isEmpty) {
      throw ApiException(
        code: 'SESSION_TOKEN_MISSING',
        message: 'The server did not return a session token.',
        statusCode: 500,
      );
    }
    await _store.writeToken(token);
    recoveryCodeToShow = showRecoveryCode ? text(result['recoveryCode']) : null;
    bootstrapData = await api.bootstrap();
    await _cacheBootstrap();
    status = AppStatus.signedIn;
    startRealtime();
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      await api.logout();
    } catch (_) {
      // Local sign-out still proceeds when the network is unavailable.
    }
    stopRealtime();
    await _store.clearToken();
    bootstrapData = <String, dynamic>{};
    pendingCall = null;
    status = AppStatus.signedOut;
    notifyListeners();
  }

  Future<void> enableAppLock({String? pin}) async {
    if (pin != null && pin.isNotEmpty) await _store.writePin(pin);
    await _store.setLockEnabled(true);
    notifyListeners();
  }

  Future<void> disableAppLock() async {
    await _store.setLockEnabled(false);
    await _store.clearPin();
    notifyListeners();
  }

  Future<bool> unlockWithBiometric() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics || await _localAuth.isDeviceSupported();
      if (!canCheck) return false;
      final ok = await _localAuth.authenticate(
        localizedReason: 'Unlock your private WhileAway space',
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
      if (ok) {
        status = AppStatus.signedIn;
        startRealtime();
        notifyListeners();
      }
      return ok;
    } catch (_) {
      return false;
    }
  }

  Future<bool> unlockWithPin(String pin) async {
    final saved = await _store.readPin();
    final ok = saved != null && saved == pin;
    if (ok) {
      status = AppStatus.signedIn;
      startRealtime();
      notifyListeners();
    }
    return ok;
  }

  void lockNow() {
    if (status == AppStatus.signedIn) {
      status = AppStatus.locked;
      stopRealtime();
      notifyListeners();
    }
  }

  void startRealtime() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) => _pollRealtime());
    unawaited(_sendPresence());
  }

  void stopRealtime() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> _sendPresence() async {
    try {
      await api.presence(clientId: clientId, view: 'app', typing: false);
    } catch (_) {}
  }

  Future<void> _pollRealtime() async {
    if (status != AppStatus.signedIn) return;
    try {
      final payload = await api.realtimeEvents(after: realtimeCursor, clientId: clientId);
      realtimeCursor = integer(payload['seq'], realtimeCursor);
      final events = payload['events'];
      if (events is List) {
        for (final raw in events) {
          final event = asMap(raw);
          final type = text(event['type']);
          if (type.startsWith('call-')) {
            pendingCall = await api.pendingCall();
          }
          if (type == 'message-created' ||
              type == 'memory-created' ||
              type == 'notification-created' ||
              type.startsWith('room-')) {
            // Refresh authoritative state after durable realtime hints.
            bootstrapData = await api.bootstrap();
            await _cacheBootstrap();
          }
        }
        notifyListeners();
      }
      await _sendPresence();
    } catch (_) {
      // Durable polling retries on the next tick; do not sign out on connectivity loss.
    }
  }

  Future<bool> continueWithCachedData() async {
    final raw = await _store.readBootstrapCache();
    if (raw == null || raw.isEmpty) return false;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return false;
      bootstrapData = Map<String, dynamic>.from(decoded);
      pendingCall = null;
      status = await _store.isLockEnabled() ? AppStatus.locked : AppStatus.signedIn;
      lastError = 'Offline mode — showing safely cached data.';
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> setAutoLockDelay(int seconds) async {
    autoLockDelaySeconds = seconds;
    await _store.writeLockDelaySeconds(seconds);
    notifyListeners();
  }

  Future<void> onAppPaused() async {
    if (!await _store.isLockEnabled()) return;
    _backgroundedAt = DateTime.now();
    if (autoLockDelaySeconds == 0 && status == AppStatus.signedIn) {
      lockNow();
    }
  }

  Future<void> onAppResumed() async {
    if (status != AppStatus.signedIn || _backgroundedAt == null) return;
    final enabled = await _store.isLockEnabled();
    if (!enabled) return;
    final away = DateTime.now().difference(_backgroundedAt!).inSeconds;
    if (away >= autoLockDelaySeconds) lockNow();
  }

  Future<void> _cacheBootstrap() async {
    if (bootstrapData.isNotEmpty) {
      await _store.writeBootstrapCache(jsonEncode(bootstrapData));
    }
  }

  Future<void> _handleUnauthorized() async {
    stopRealtime();
    await _store.clearToken();
    await _store.clearBootstrapCache();
    bootstrapData = <String, dynamic>{};
    status = AppStatus.signedOut;
    lastError = 'Your session expired. Please sign in again.';
    notifyListeners();
  }

  static String _makeClientId() {
    final r = Random.secure().nextInt(1 << 32).toRadixString(16);
    return 'flutter_${DateTime.now().millisecondsSinceEpoch}_$r';
  }

  String _platform() {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.android:
        return 'android';
      default:
        return 'web';
    }
  }

  @override
  void dispose() {
    stopRealtime();
    client.close();
    super.dispose();
  }
}
