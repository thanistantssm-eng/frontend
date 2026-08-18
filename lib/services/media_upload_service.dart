import 'dart:typed_data';

import '../core/network/api_exception.dart';
import '../core/utils/json_utils.dart';
import '../data/whileaway_api.dart';

class MediaUploadResult {
  const MediaUploadResult({required this.id, required this.media});
  final String id;
  final Map<String, dynamic> media;
}

class MediaUploadService {
  const MediaUploadService(this.api);
  final WhileAwayApi api;

  Future<MediaUploadResult> upload({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    required String purpose,
  }) async {
    final intent = await api.mediaIntent(
      purpose: purpose,
      fileName: fileName,
      mimeType: mimeType,
      byteSize: bytes.length,
    );
    final media = asMap(intent['media']);
    final upload = asMap(intent['upload']);
    final id = text(media['id'] ?? intent['mediaId']);
    final url = text(upload['url']);
    if (id.isEmpty || url.isEmpty) {
      throw ApiException(
        code: 'MEDIA_INTENT_INVALID',
        message: 'The server did not return a valid private upload intent.',
        statusCode: 500,
      );
    }
    final headers = <String, String>{};
    final rawHeaders = upload['headers'];
    if (rawHeaders is Map) {
      for (final entry in rawHeaders.entries) {
        headers[entry.key.toString()] = entry.value.toString();
      }
    }
    // The signed object-storage URL is intentionally uploaded without the API bearer token.
    await api.putSignedBytes(url, bytes, headers);
    final completed = await api.completeMedia(id);
    return MediaUploadResult(id: id, media: asMap(completed['media']).isEmpty ? media : asMap(completed['media']));
  }
}
