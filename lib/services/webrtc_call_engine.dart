import 'dart:async';

import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../core/utils/json_utils.dart';
import '../data/whileaway_api.dart';

class WebRtcCallEngine {
  WebRtcCallEngine({required this.api, required this.clientId});
  final WhileAwayApi api;
  final String clientId;
  final RTCVideoRenderer localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer remoteRenderer = RTCVideoRenderer();
  RTCPeerConnection? _pc;
  MediaStream? _local;
  String? callId;
  bool video = false;
  bool muted = false;
  bool cameraEnabled = true;
  bool initialized = false;

  Future<void> initialize({required bool withVideo}) async {
    video = withVideo;
    await localRenderer.initialize();
    await remoteRenderer.initialize();
    final config = await api.callConfig();
    final iceServers = config['iceServers'] is List ? config['iceServers'] : const [];
    _pc = await createPeerConnection({'iceServers': iceServers});
    _pc!.onTrack = (event) {
      if (event.streams.isNotEmpty) remoteRenderer.srcObject = event.streams.first;
    };
    _pc!.onIceCandidate = (candidate) async {
      if (callId == null || candidate.candidate == null) return;
      await api.realtimeSignal(
        type: 'ice-candidate',
        clientId: clientId,
        payload: {'callId': callId, 'candidate': candidate.toMap()},
      );
    };
    _local = await navigator.mediaDevices.getUserMedia({'audio': true, 'video': withVideo});
    localRenderer.srcObject = _local;
    for (final track in _local!.getTracks()) {
      await _pc!.addTrack(track, _local!);
    }
    initialized = true;
  }

  Future<Map<String, dynamic>> start() async {
    final offer = await _pc!.createOffer();
    await _pc!.setLocalDescription(offer);
    final call = await api.startCall(kind: video ? 'video' : 'audio', clientId: clientId, offerSdp: offer.sdp);
    callId = text(call['id'] ?? call['callId']);
    return call;
  }

  Future<void> answer(Map<String, dynamic> call) async {
    callId = text(call['id'] ?? call['callId']);
    final offerSdp = text(call['offerSdp'] ?? asMap(call['offer'])['sdp']);
    if (offerSdp.isNotEmpty) {
      await _pc!.setRemoteDescription(RTCSessionDescription(offerSdp, 'offer'));
    }
    final answer = await _pc!.createAnswer();
    await _pc!.setLocalDescription(answer);
    await api.answerCall(callId!, clientId: clientId, answerSdp: answer.sdp);
  }

  Future<void> applyRemoteAnswer(String sdp) async {
    if (sdp.isNotEmpty) await _pc?.setRemoteDescription(RTCSessionDescription(sdp, 'answer'));
  }

  Future<void> addRemoteIce(Map<String, dynamic> raw) async {
    final candidate = text(raw['candidate']);
    if (candidate.isEmpty) return;
    await _pc?.addCandidate(RTCIceCandidate(candidate, text(raw['sdpMid']), integer(raw['sdpMLineIndex'])));
  }

  void toggleMute() {
    muted = !muted;
    for (final track in _local?.getAudioTracks() ?? <MediaStreamTrack>[]) { track.enabled = !muted; }
  }

  void toggleCamera() {
    cameraEnabled = !cameraEnabled;
    for (final track in _local?.getVideoTracks() ?? <MediaStreamTrack>[]) { track.enabled = cameraEnabled; }
  }

  Future<void> flipCamera() async {
    final tracks = _local?.getVideoTracks() ?? <MediaStreamTrack>[];
    if (tracks.isNotEmpty) await Helper.switchCamera(tracks.first);
  }

  Future<void> end({String reason = 'ended'}) async {
    if (callId != null) { try { await api.endCall(callId!, reason: reason); } catch (_) {} }
    await dispose();
  }

  Future<void> dispose() async {
    for (final track in _local?.getTracks() ?? <MediaStreamTrack>[]) { track.stop(); }
    await _local?.dispose();
    await _pc?.close();
    localRenderer.srcObject = null;
    remoteRenderer.srcObject = null;
    await localRenderer.dispose();
    await remoteRenderer.dispose();
  }
}
