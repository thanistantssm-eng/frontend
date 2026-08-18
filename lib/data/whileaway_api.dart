import 'dart:typed_data';

import '../core/network/api_client.dart';
import '../core/utils/json_utils.dart';

class WhileAwayApi {
  WhileAwayApi(this.client);

  final ApiClient client;

  Future<Map<String, dynamic>> health() async => asMap(await client.get('/health'));
  Future<Map<String, dynamic>> readiness() async => asMap(await client.get('/readiness'));

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
    Map<String, dynamic>? device,
  }) async => asMap(await client.post('/auth/login', body: {
        'username': username.trim().toLowerCase(),
        'password': password,
        if (device != null) 'device': device,
      }));

  Future<Map<String, dynamic>> register({
    required String username,
    required String displayName,
    required String password,
    required bool acceptTerms,
    String? timezone,
    Map<String, dynamic>? device,
  }) async => asMap(await client.post('/auth/register', body: {
        'username': username.trim().toLowerCase(),
        'displayName': displayName.trim(),
        'password': password,
        'acceptTerms': acceptTerms,
        if (timezone != null) 'timezone': timezone,
        if (device != null) 'device': device,
      }));

  Future<Map<String, dynamic>> registerWithInvite({
    required String inviteCode,
    required String username,
    required String displayName,
    required String password,
    required bool acceptTerms,
    String? timezone,
    Map<String, dynamic>? device,
  }) async => asMap(await client.post('/auth/register-with-invite', body: {
        'inviteCode': inviteCode.trim().toUpperCase(),
        'username': username.trim().toLowerCase(),
        'displayName': displayName.trim(),
        'password': password,
        'acceptTerms': acceptTerms,
        if (timezone != null) 'timezone': timezone,
        if (device != null) 'device': device,
      }));

  Future<Map<String, dynamic>> recoveryReset({
    required String username,
    required String recoveryCode,
    required String newPassword,
  }) async => asMap(await client.post('/auth/recovery/reset', body: {
        'username': username.trim().toLowerCase(),
        'recoveryCode': recoveryCode.trim(),
        'newPassword': newPassword,
      }));

  Future<void> logout() async { await client.post('/auth/logout'); }
  Future<void> logoutAll({bool keepCurrent = true}) async {
    await client.post('/auth/logout-all', body: {'keepCurrent': keepCurrent});
  }
  Future<Map<String, dynamic>> authMe() async => asMap(await client.get('/auth/me'));
  Future<Map<String, dynamic>> sessions() async => asMap(await client.get('/auth/sessions'));
  Future<void> revokeSession(String id) async { await client.delete('/auth/sessions/$id'); }
  Future<void> changePassword(String currentPassword, String newPassword) async {
    await client.post(
      '/auth/password/change',
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
  }
  Future<Map<String, dynamic>> regenerateRecoveryCode(String currentPassword) async =>
      asMap(await client.post('/auth/recovery-code/regenerate', body: {
        'currentPassword': currentPassword,
      }));

  Future<Map<String, dynamic>> invitePreview(String code) async =>
      asMap(await client.get('/invites/${Uri.encodeComponent(code.trim().toUpperCase())}'));
  Future<Map<String, dynamic>> createInvite() async => asMap(await client.post('/invites'));
  Future<Map<String, dynamic>> revokeInvite(String id) async =>
      asMap(await client.delete('/invites/$id'));

  Future<Map<String, dynamic>> bootstrap() async => asMap(await client.get('/bootstrap'));
  Future<Map<String, dynamic>> me() async => asMap(await client.get('/me'));
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> body) async =>
      asMap(await client.patch('/me/profile', body: body));
  Future<Map<String, dynamic>> updateAppearance(Map<String, dynamic> body) async =>
      asMap(await client.patch('/me/appearance', body: body));

  Future<Map<String, dynamic>> space() async => asMap(await client.get('/space'));
  Future<Map<String, dynamic>> updateSpace(Map<String, dynamic> body) async =>
      asMap(await client.patch('/space', body: body));
  Future<Map<String, dynamic>> spaceAccess() async => asMap(await client.get('/space/access'));
  Future<Map<String, dynamic>> startTrial() async => asMap(await client.post('/space/trial/start'));
  Future<Map<String, dynamic>> setAbsence(bool enabled, {String? expectedReturnAt}) async =>
      asMap(await client.put('/space/absence', body: {
        'enabled': enabled,
        if (expectedReturnAt != null) 'expectedReturnAt': expectedReturnAt,
      }));
  Future<Map<String, dynamic>> checkIn() async => asMap(await client.post('/space/checkin'));
  Future<Map<String, dynamic>> streak() async => asMap(await client.get('/space/streak'));
  Future<Map<String, dynamic>> anniversary() async => asMap(await client.get('/space/anniversary'));
  Future<List<Map<String, dynamic>>> themes() async {
    final data = await client.get('/themes');
    if (data is List) return mapList(data);
    final map = asMap(data);
    return mapList(map['items'] ?? map['themes']);
  }
  Future<Map<String, dynamic>> applyTheme({
    required String themeId,
    String? accent,
    int? radius,
  }) async => asMap(await client.put('/space/theme', body: {
        'themeId': themeId,
        if (accent != null) 'accent': accent,
        if (radius != null) 'radius': radius,
      }));
  Future<Map<String, dynamic>> disconnectPartner(String password, String confirmation) async =>
      asMap(await client.post('/space/disconnect-partner', body: {
        'currentPassword': password,
        'confirmation': confirmation,
      }));
  Future<Map<String, dynamic>> archiveSpace(String password, String confirmation) async =>
      asMap(await client.post('/space/archive', body: {
        'currentPassword': password,
        'confirmation': confirmation,
      }));

  Future<Map<String, dynamic>> memories({Map<String, String>? query}) async =>
      asMap(await client.get('/memories', query: query));
  Future<Map<String, dynamic>> memory(String id) async =>
      asMap(await client.get('/memories/$id'));
  Future<Map<String, dynamic>> createMemory(Map<String, dynamic> body) async =>
      asMap(await client.post('/memories', body: body));
  Future<Map<String, dynamic>> updateMemory(String id, Map<String, dynamic> body) async =>
      asMap(await client.patch('/memories/$id', body: body));
  Future<void> deleteMemory(String id) async { await client.delete('/memories/$id'); }
  Future<Map<String, dynamic>> addMemoryComment(String id, String body) async =>
      asMap(await client.post('/memories/$id/comments', body: {'body': body}));
  Future<void> deleteMemoryComment(String id, String commentId) async {
    await client.delete('/memories/$id/comments/$commentId');
  }
  Future<Map<String, dynamic>> reactMemory(String id, String? emoji) async =>
      asMap(await client.put('/memories/$id/reaction', body: {'emoji': emoji}));

  Future<Map<String, dynamic>> messages({String? cursor, int limit = 50}) async =>
      asMap(await client.get('/messages', query: {
        'limit': '$limit',
        if (cursor != null) 'cursor': cursor,
      }));
  Future<Map<String, dynamic>> sendMessage({
    String? body,
    List<String>? mediaIds,
    String? replyToId,
    String? clientMessageId,
  }) async => asMap(await client.post('/messages', body: {
        if (body != null) 'body': body,
        if (mediaIds != null) 'mediaIds': mediaIds,
        if (replyToId != null) 'replyToId': replyToId,
        if (clientMessageId != null) 'clientMessageId': clientMessageId,
      }));
  Future<void> deleteMessage(String id) async { await client.delete('/messages/$id'); }
  Future<Map<String, dynamic>> reactMessage(String id, String? emoji) async =>
      asMap(await client.put('/messages/$id/reaction', body: {'emoji': emoji}));
  Future<Map<String, dynamic>> markMessagesRead(String upToMessageId) async =>
      asMap(await client.post('/messages/read', body: {'upToMessageId': upToMessageId}));
  Future<Map<String, dynamic>> searchMessages(String q, {int limit = 50}) async =>
      asMap(await client.get('/messages/search', query: {'q': q, 'limit': '$limit'}));
  Future<int> unreadMessages() async => integer(asMap(await client.get('/messages/unread-count'))['count']);

  Future<Map<String, dynamic>> sendPing(String type, {String? message}) async =>
      asMap(await client.post('/pings', body: {
        'type': type,
        if (message != null && message.trim().isNotEmpty) 'message': message.trim(),
      }));
  Future<Map<String, dynamic>> notifications({int limit = 30, String? cursor, bool? unread}) async =>
      asMap(await client.get('/notifications', query: {
        'limit': '$limit',
        if (cursor != null) 'cursor': cursor,
        if (unread != null) 'unread': '$unread',
      }));
  Future<int> unreadNotifications() async =>
      integer(asMap(await client.get('/notifications/unread-count'))['count']);
  Future<Map<String, dynamic>> markNotificationRead(String id) async =>
      asMap(await client.patch('/notifications/$id/read'));
  Future<Map<String, dynamic>> markAllNotificationsRead() async =>
      asMap(await client.post('/notifications/read-all'));
  Future<Map<String, dynamic>> deleteReadNotifications() async =>
      asMap(await client.delete('/notifications/read'));
  Future<void> deleteNotification(String id) async { await client.delete('/notifications/$id'); }
  Future<Map<String, dynamic>> reactNotification(String id, String emoji) async =>
      asMap(await client.put('/notifications/$id/reaction', body: {'emoji': emoji}));
  Future<Map<String, dynamic>> notificationPreferences() async =>
      asMap(await client.get('/notification-preferences'));
  Future<Map<String, dynamic>> updateNotificationPreferences(Map<String, dynamic> body) async =>
      asMap(await client.patch('/notification-preferences', body: body));
  Future<Map<String, dynamic>> registerPushDevice(Map<String, dynamic> body) async =>
      asMap(await client.put('/devices/push-token', body: body));
  Future<void> removePushDevice(String deviceId) async { await client.delete('/devices/$deviceId/push-token'); }

  Future<Map<String, dynamic>> realtimeTicket({String? clientId}) async =>
      asMap(await client.post('/realtime/ticket', body: {if (clientId != null) 'clientId': clientId}));
  Future<Map<String, dynamic>> presence({
    required String clientId,
    String? view,
    bool? typing,
  }) async => asMap(await client.put('/realtime/presence', body: {
        'clientId': clientId,
        if (view != null) 'view': view,
        if (typing != null) 'typing': typing,
      }));
  Future<Map<String, dynamic>> realtimeEvents({int after = 0, String? clientId}) async =>
      asMap(await client.get('/realtime/events', query: {
        'after': '$after',
        if (clientId != null) 'clientId': clientId,
      }));
  Future<Map<String, dynamic>> realtimeSignal({
    required String type,
    String? clientId,
    String? toClientId,
    Map<String, dynamic>? payload,
  }) async => asMap(await client.post('/realtime/signal', body: {
        'type': type,
        if (clientId != null) 'clientId': clientId,
        if (toClientId != null) 'toClientId': toClientId,
        if (payload != null) 'payload': payload,
      }));

  Future<Map<String, dynamic>> togetherState() async => asMap(await client.get('/together/state'));
  Future<List<Map<String, dynamic>>> togetherHistory({int limit = 20}) async {
    final data = asMap(await client.get('/together/history', query: {'limit': '$limit'}));
    return mapList(data['items']);
  }
  Future<Map<String, dynamic>> setTogetherMedia({
    required String source,
    String kind = 'video',
    String? title,
  }) async => asMap(await client.put('/together/media', body: {
        'source': source,
        'kind': kind,
        if (title != null) 'title': title,
      }));
  Future<Map<String, dynamic>> controlTogether({
    required String action,
    double? position,
    bool? isPlaying,
  }) async => asMap(await client.post('/together/control', body: {
        'action': action,
        if (position != null) 'position': position,
        if (isPlaying != null) 'isPlaying': isPlaying,
      }));

  Future<Map<String, dynamic>> callConfig() async => asMap(await client.get('/calls/config'));
  Future<Map<String, dynamic>?> pendingCall() async {
    final value = await client.get('/calls/pending');
    if (value == null) return null;
    final map = asMap(value);
    return map.isEmpty ? null : map;
  }
  Future<Map<String, dynamic>> startCall({
    required String kind,
    String? clientId,
    String? offerSdp,
  }) async => asMap(await client.post('/calls', body: {
        'kind': kind,
        if (clientId != null) 'clientId': clientId,
        if (offerSdp != null) 'offerSdp': offerSdp,
      }));
  Future<Map<String, dynamic>> callState(String id) async => asMap(await client.get('/calls/$id'));
  Future<Map<String, dynamic>> answerCall(String id, {String? clientId, String? answerSdp}) async =>
      asMap(await client.post('/calls/$id/answer', body: {
        if (clientId != null) 'clientId': clientId,
        if (answerSdp != null) 'answerSdp': answerSdp,
      }));
  Future<Map<String, dynamic>> rejectCall(String id) async =>
      asMap(await client.post('/calls/$id/reject'));
  Future<Map<String, dynamic>> endCall(String id, {String reason = 'ended'}) async =>
      asMap(await client.post('/calls/$id/end', body: {'reason': reason}));

  Future<Map<String, dynamic>> mediaIntent({
    required String purpose,
    required String fileName,
    required String mimeType,
    required int byteSize,
  }) async => asMap(await client.post('/media/intents', body: {
        'purpose': purpose,
        'fileName': fileName,
        'mimeType': mimeType,
        'byteSize': byteSize,
      }));
  Future<Map<String, dynamic>> completeMedia(String id, {int? width, int? height, int? durationMs}) async =>
      asMap(await client.post('/media/$id/complete', body: {
        if (width != null) 'width': width,
        if (height != null) 'height': height,
        if (durationMs != null) 'durationMs': durationMs,
      }));
  Future<Map<String, dynamic>> mediaAccess(String id) async =>
      asMap(await client.get('/media/$id/access'));
  Future<void> deleteMedia(String id) async { await client.delete('/media/$id'); }
  Future<void> putSignedBytes(String url, Uint8List bytes, Map<String, String> headers) async {
    await client.putSignedBytes(url: url, bytes: bytes, headers: headers);
  }

  Future<List<Map<String, dynamic>>> plans() async {
    final value = await client.get('/plans');
    if (value is List) return mapList(value);
    final data = asMap(value);
    return mapList(data['plans'] ?? data['items']);
  }
  Future<Map<String, dynamic>> createPayment(Map<String, dynamic> body) async =>
      asMap(await client.post('/payments', body: body));
  Future<Map<String, dynamic>> paymentStatus(String id) async =>
      asMap(await client.get('/payments/$id/status'));
  Future<Map<String, dynamic>> completeTestPayment(String orderId, String result) async =>
      asMap(await client.post('/payments/test/complete', body: {'orderId': orderId, 'result': result}));

  Future<Map<String, dynamic>> search(String q, {int limit = 20}) async =>
      asMap(await client.get('/search', query: {'q': q, 'limit': '$limit'}));
  Future<Uint8List> exportPdf() => client.downloadBytes('/export/pdf');
  Future<Uint8List> exportJson() => client.downloadBytes('/export/json');

  Future<Map<String, dynamic>> deletionStatus() async =>
      asMap(await client.get('/account/deletion'));
  Future<Map<String, dynamic>> requestDeletion(String currentPassword, String confirmation) async =>
      asMap(await client.post('/account/deletion', body: {
        'currentPassword': currentPassword,
        'confirmation': confirmation,
      }));
  Future<Map<String, dynamic>> cancelDeletion() async =>
      asMap(await client.delete('/account/deletion'));
}
