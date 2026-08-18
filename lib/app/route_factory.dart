import 'package:flutter/material.dart';

import '../core/theme/whileaway_theme.dart';
import '../core/utils/json_utils.dart';
import '../ui/screens/auth/auth_screens.dart';
import '../ui/screens/features/chat_screens.dart';
import '../ui/screens/features/memory_screens.dart';
import '../ui/screens/features/ping_notifications.dart';
import '../ui/screens/features/together_calls.dart';
import '../ui/screens/main/main_shell.dart';
import '../ui/screens/settings/settings_screens.dart';
import '../ui/screens/system/catalog_screens.dart';
import '../ui/widgets/wa_components.dart';
import 'route_names.dart';

class WaRouteFactory {
  static Route<dynamic> generate(RouteSettings settings) {
    final args = settings.arguments;
    final map = args is Map ? Map<String, dynamic>.from(args) : <String, dynamic>{};
    Widget screen;
    switch (settings.name) {
      case WaRoutes.splash: screen = const SplashScreen(); break;
      case WaRoutes.offlineStartup: screen = const OfflineStartupScreen(); break;
      case WaRoutes.appUnlock: screen = const AppUnlockScreen(); break;
      case WaRoutes.welcome: screen = const WelcomeScreen(); break;
      case WaRoutes.signIn: screen = const SignInScreen(); break;
      case WaRoutes.createAccount: screen = const CreateAccountScreen(); break;
      case WaRoutes.recoveryCode: screen = const RecoveryCodeScreen(); break;
      case WaRoutes.firstTimeSpaceSetup: screen = const FirstTimeSpaceSetupScreen(); break;
      case WaRoutes.invitePartner: screen = const InvitePartnerScreen(); break;
      case WaRoutes.joinInvite: screen = const JoinInviteScreen(); break;
      case WaRoutes.invitePreview: screen = const InviteStateScreen(kind: 'preview'); break;
      case WaRoutes.invalidInvite: screen = const InviteStateScreen(kind: 'invalid'); break;
      case WaRoutes.expiredInvite: screen = const InviteStateScreen(kind: 'expired'); break;
      case WaRoutes.spaceFull: screen = const InviteStateScreen(kind: 'full'); break;
      case WaRoutes.recoveryReset: screen = const RecoveryResetScreen(); break;
      case WaRoutes.newRecoveryCode: screen = const RecoveryCodeScreen(isReset: true); break;
      case WaRoutes.home: screen = const MainShell(initialIndex: 0); break;
      case WaRoutes.memories: screen = const MainShell(initialIndex: 1); break;
      case WaRoutes.memorySearch: screen = const MemorySearchScreen(); break;
      case WaRoutes.memoryFilter: screen = _sheetRoute(const MemoryFilterSheet()); break;
      case WaRoutes.createType: screen = _sheetRoute(const CreateTypeSheet()); break;
      case WaRoutes.memoryComposer: screen = MemoryComposerScreen(initial: map); break;
      case WaRoutes.drafts: screen = const DraftsScreen(); break;
      case WaRoutes.memoryDetail: screen = MemoryDetailScreen(initial: map); break;
      case WaRoutes.lockedCapsule: screen = LockedCapsuleScreen(data: map); break;
      case WaRoutes.capsuleReady: screen = CapsuleReadyScreen(data: map); break;
      case WaRoutes.capsuleReveal: screen = CapsuleRevealScreen(data: map); break;
      case WaRoutes.mediaViewer: screen = MediaViewerScreen(url: args is String ? args : text(map['url'])); break;
      case WaRoutes.chat: screen = const MainShell(initialIndex: 3); break;
      case WaRoutes.messageActions: screen = const SimpleFeatureScreen(title: 'Message Actions', icon: Icons.touch_app_outlined, message: 'Reply, react, copy, view media and delete your own message. These actions are also available by long-pressing a chat bubble.'); break;
      case WaRoutes.attachmentSheet: screen = const AttachmentSheetScreen(); break;
      case WaRoutes.attachmentPreview: screen = const SimpleFeatureScreen(title: 'Attachment Preview', icon: Icons.attachment_rounded, message: 'Preview the selected private attachment, add a caption, remove it, or send it through the private-media pipeline.'); break;
      case WaRoutes.voiceRecording: screen = const VoiceRecordingScreen(); break;
      case WaRoutes.voicePreview: screen = VoicePreviewScreen(data: map); break;
      case WaRoutes.chatSearch: screen = const ChatSearchScreen(); break;
      case WaRoutes.sendPing: screen = const PingStandaloneScreen(); break;
      case WaRoutes.notifications: screen = const NotificationsScreen(); break;
      case WaRoutes.togetherEntry: screen = const TogetherEntryScreen(); break;
      case WaRoutes.togetherLocked: screen = const SimpleFeatureScreen(title: 'Together Locked', icon: Icons.lock_outline_rounded, message: 'This shared-room feature is not included in the current access level.'); break;
      case WaRoutes.providerPicker: screen = const ProviderPickerScreen(); break;
      case WaRoutes.loadSharedMedia: screen = LoadSharedMediaScreen(provider: args?.toString()); break;
      case WaRoutes.activeTogetherRoom: screen = ActiveTogetherRoomScreen(initial: map); break;
      case WaRoutes.togetherReconnecting: screen = const SimpleFeatureScreen(title: 'Reconnecting Together', icon: Icons.sync_problem_rounded, message: 'WhileAway keeps the room state and retries. Use Sync now when playback drift is detected.'); break;
      case WaRoutes.outgoingCall: screen = CallScreen(video: text(map['kind']) == 'video', initial: map); break;
      case WaRoutes.incomingCall: screen = IncomingCallScreen(call: map); break;
      case WaRoutes.audioCall: screen = CallScreen(video: false, initial: map); break;
      case WaRoutes.videoCall: screen = CallScreen(video: true, initial: map); break;
      case WaRoutes.loveStudio: screen = const LoveStudioScreen(); break;
      case WaRoutes.callEnded: screen = CallEndedScreen(data: map); break;
      case WaRoutes.usHub: screen = const MainShell(initialIndex: 4); break;
      case WaRoutes.myProfile: screen = const MyProfileScreen(); break;
      case WaRoutes.photoSource: screen = const SimpleFeatureScreen(title: 'Photo Source', icon: Icons.add_a_photo_outlined, message: 'Choose Camera or Gallery. Profile and appearance screens use the platform picker and private upload flow.'); break;
      case WaRoutes.photoCrop: screen = const SimpleFeatureScreen(title: 'Photo Crop Editor', icon: Icons.crop_rounded, message: 'Drag, pinch, zoom, rotate, reset and confirm the profile-photo crop before upload.'); break;
      case WaRoutes.partnerDetail: screen = const PartnerDetailScreen(); break;
      case WaRoutes.relationshipDetails: screen = const RelationshipDetailsScreen(); break;
      case WaRoutes.partnerSharedSpace: screen = const PartnerSharedSpaceScreen(); break;
      case WaRoutes.appearance: screen = const AppearanceScreen(); break;
      case WaRoutes.plans: screen = const PlansScreen(); break;
      case WaRoutes.checkout: screen = CheckoutScreen(plan: map); break;
      case WaRoutes.paymentSuccess: screen = PaymentStateScreen(success: true, data: map); break;
      case WaRoutes.paymentFailedPending: screen = PaymentStateScreen(success: false, data: map); break;
      case WaRoutes.settingsHub: screen = const SettingsHubScreen(); break;
      case WaRoutes.accountSettings: screen = const AccountSettingsScreen(); break;
      case WaRoutes.changePassword: screen = const ChangePasswordScreen(); break;
      case WaRoutes.recoveryCodeManagement: screen = const RecoveryCodeManagementScreen(); break;
      case WaRoutes.securityHub: screen = const SecurityHubScreen(); break;
      case WaRoutes.appLockSettings: screen = const AppLockSettingsScreen(); break;
      case WaRoutes.devicesSessions: screen = const DevicesSessionsScreen(); break;
      case WaRoutes.sessionDetail: screen = const SimpleFeatureScreen(title: 'Session Detail', icon: Icons.devices_rounded, message: 'Review a signed-in device and revoke that specific server session.'); break;
      case WaRoutes.notificationPreferences: screen = const NotificationPreferencesScreen(); break;
      case WaRoutes.dataExport: screen = const DataExportScreen(); break;
      case WaRoutes.storageBreakdown: screen = const StorageBreakdownScreen(); break;
      case WaRoutes.disconnectLeave: screen = const DestructiveFlowScreen(kind: 'disconnect'); break;
      case WaRoutes.archiveSpace: screen = const DestructiveFlowScreen(kind: 'archive'); break;
      case WaRoutes.deleteAccount: screen = const DestructiveFlowScreen(kind: 'deleteAccount'); break;
      case WaRoutes.deletionScheduled: screen = DeletionScheduledScreen(data: map); break;
      case WaRoutes.deleteSharedSpace: screen = const DestructiveFlowScreen(kind: 'deleteSpace'); break;
      case WaRoutes.helpAbout: screen = HelpAboutScreen(section: args is String ? args : null); break;
      case WaRoutes.cameraPermission: screen = const PermissionScreen(kind: 'camera'); break;
      case WaRoutes.microphonePermission: screen = const PermissionScreen(kind: 'microphone'); break;
      case WaRoutes.photoPermission: screen = const PermissionScreen(kind: 'photos'); break;
      case WaRoutes.notificationPermission: screen = const PermissionScreen(kind: 'notifications'); break;
      case WaRoutes.genericLoading: screen = const WaScaffold(body: WaLoading()); break;
      case WaRoutes.genericEmpty: screen = const SimpleFeatureScreen(title: 'Nothing here yet', icon: Icons.favorite_border_rounded, message: 'Every empty state has one clear next action.'); break;
      case WaRoutes.offlineReconnecting: screen = const SimpleFeatureScreen(title: 'Offline', icon: Icons.cloud_off_rounded, message: 'Cached safe content remains visible where possible. WhileAway does not sign you out just because the network is unavailable.'); break;
      case WaRoutes.serverError: screen = const SimpleFeatureScreen(title: 'Something went wrong', icon: Icons.error_outline_rounded, message: 'A friendly retry state is shown instead of raw SQL, stack traces or “Failed to fetch”.'); break;
      case WaRoutes.uploadFailure: screen = const SimpleFeatureScreen(title: 'Upload failed', icon: Icons.cloud_upload_outlined, message: 'Retry, remove the attachment, or keep the draft/message safe locally where appropriate.'); break;
      case WaRoutes.sessionExpired: screen = const SimpleFeatureScreen(title: 'Session expired', icon: Icons.lock_clock_outlined, message: 'A confirmed 401 clears the secure token and returns to Sign In.'); break;
      case WaRoutes.confirmationDialog: screen = const SimpleFeatureScreen(title: 'Confirmation System', icon: Icons.help_outline_rounded, message: 'Destructive actions always explain the consequence and require an explicit confirmation.'); break;
      case WaRoutes.toastSnackbar: screen = const SimpleFeatureScreen(title: 'Toast / Snackbar', icon: Icons.notifications_active_outlined, message: 'Short deterministic feedback follows successful actions and recoverable errors.'); break;
      case WaRoutes.nativeShare: screen = const SimpleFeatureScreen(title: 'Native Share', icon: Icons.ios_share_rounded, message: 'Exports and supported links hand off to the platform share/save sheet.'); break;
      case WaRoutes.miniTogetherPlayer: screen = const SimpleFeatureScreen(title: 'Together Mini-player', icon: Icons.play_circle_outline_rounded, message: 'When a provider permits background continuation, play/pause, ±10s and return-to-room controls remain reachable.'); break;
      case WaRoutes.miniActiveCall: screen = const SimpleFeatureScreen(title: 'Active Call', icon: Icons.call_outlined, message: 'Back minimizes an active call instead of silently ending it.'); break;
      default: screen = const SimpleFeatureScreen(title: 'WhileAway', icon: Icons.favorite_border_rounded, message: 'This route is not registered.');
    }
    return MaterialPageRoute<void>(settings: settings, builder: (_) => screen);
  }

  static Widget _sheetRoute(Widget child) => Scaffold(
        backgroundColor: WaColors.ivory,
        body: SafeArea(child: Align(alignment: Alignment.bottomCenter, child: child)),
      );
}
