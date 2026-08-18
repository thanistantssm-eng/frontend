import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/route_names.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/whileaway_theme.dart';
import '../../../core/utils/json_utils.dart';
import '../../../services/media_upload_service.dart';
import '../../../state/app_scope.dart';
import '../../widgets/wa_components.dart';

class SettingsHubScreen extends StatelessWidget{const SettingsHubScreen({super.key});@override Widget build(BuildContext context)=>_settingsPage(context,'Settings',[
  (Icons.person_outline_rounded,'Account','Profile, password, recovery code',WaRoutes.accountSettings,false),
  (Icons.people_outline_rounded,'Partner & Shared Space','Invite, absence, disconnect',WaRoutes.partnerSharedSpace,false),
  (Icons.shield_outlined,'Privacy & Security','App lock, devices and sessions',WaRoutes.securityHub,false),
  (Icons.notifications_none_rounded,'Notifications','Pings, chat, calls and capsules',WaRoutes.notificationPreferences,false),
  (Icons.palette_outlined,'Appearance','Theme and backgrounds',WaRoutes.appearance,false),
  (Icons.workspace_premium_outlined,'Plan & Billing','Access and billing states',WaRoutes.plans,false),
  (Icons.download_outlined,'Data & Export','Memory book and JSON backup',WaRoutes.dataExport,false),
  (Icons.devices_outlined,'Active Sessions','Review signed-in devices',WaRoutes.devicesSessions,false),
  (Icons.help_outline_rounded,'Help & About','How WhileAway works',WaRoutes.helpAbout,false),
],footer:OutlinedButton.icon(onPressed:()async{if(await waConfirm(context,title:'Sign out?',message:'Your private data remains on the server. This device will remove its session token.'))await AppScope.read(context).signOut();},icon:const Icon(Icons.logout_rounded),label:const Text('Sign out')));}

Widget _settingsPage(BuildContext context,String title,List<(IconData,String,String,String,bool)>items,{Widget?footer})=>WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.fromLTRB(16,8,16,32),children:[WaPageHeader(title:title,leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:18),WaCard(child:Column(children:[for(int i=0;i<items.length;i++)...[WaActionTile(icon:items[i].$1,title:items[i].$2,subtitle:items[i].$3,danger:items[i].$5,onTap:()=>Navigator.pushNamed(context,items[i].$4)),if(i<items.length-1)const Divider()]])),if(footer!=null)...[const SizedBox(height:18),footer]])));

class AccountSettingsScreen extends StatelessWidget{const AccountSettingsScreen({super.key});@override Widget build(BuildContext context)=>_settingsPage(context,'Account',[
  (Icons.person_outline_rounded,'My profile','Name, bio and photo',WaRoutes.myProfile,false),(Icons.password_rounded,'Change password','Revoke other sessions after update',WaRoutes.changePassword,false),(Icons.key_rounded,'Recovery code','Create or replace your recovery code',WaRoutes.recoveryCodeManagement,false),(Icons.lock_outline_rounded,'App lock','Biometric or PIN lock on this device',WaRoutes.appLockSettings,false),(Icons.delete_outline_rounded,'Delete account','Account lifecycle and data warning',WaRoutes.deleteAccount,true),
]);}
class SecurityHubScreen extends StatelessWidget{const SecurityHubScreen({super.key});@override Widget build(BuildContext context)=>_settingsPage(context,'Security',[(Icons.password_rounded,'Change Password','Secure your account',WaRoutes.changePassword,false),(Icons.key_rounded,'Recovery Code','Manage account recovery',WaRoutes.recoveryCodeManagement,false),(Icons.fingerprint_rounded,'App Lock','Biometric / PIN and auto-lock',WaRoutes.appLockSettings,false),(Icons.devices_outlined,'Devices & Sessions','Review and revoke sessions',WaRoutes.devicesSessions,false),(Icons.privacy_tip_outlined,'Privacy Controls','Private media and lock-screen behavior',WaRoutes.notificationPreferences,false),(Icons.history_rounded,'Security Activity','Session and account activity',WaRoutes.devicesSessions,false)]);}

class MyProfileScreen extends StatefulWidget{const MyProfileScreen({super.key});@override State<MyProfileScreen> createState()=>_MyProfileScreenState();}
class _MyProfileScreenState extends State<MyProfileScreen>{late final display=TextEditingController(text:text(AppScope.read(context).user['displayName']));late final bio=TextEditingController(text:text(AppScope.read(context).user['bio']));bool busy=false;String?avatarId,error;@override void dispose(){display.dispose();bio.dispose();super.dispose();}
 Future<void>choose()async{final x=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:88,maxWidth:1600);if(x==null)return;setState(()=>busy=true);try{final bytes=await x.readAsBytes();final r=await MediaUploadService(AppScope.read(context).api).upload(bytes:bytes,fileName:x.name,mimeType:x.name.toLowerCase().endsWith('.png')?'image/png':'image/jpeg',purpose:'avatar');avatarId=r.id;if(mounted)waSnack(context,'Photo ready. Save your profile to apply it.');}on ApiException catch(e){setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}}
 Future<void>save()async{setState(()=>{busy=true,error=null});try{await AppScope.read(context).api.updateProfile({'displayName':display.text.trim(),'bio':bio.text.trim(),if(avatarId!=null)'avatarMediaId':avatarId});await AppScope.read(context).refreshBootstrap();if(mounted)waSnack(context,'Profile updated');}on ApiException catch(e){if(mounted)setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext context){final u=AppScope.of(context).user;return WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:'My Profile',leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:24),Center(child:Stack(children:[CircleAvatar(radius:54,backgroundColor:WaColors.blushStrong,child:Text(text(u['displayName'],fallback:'Y')[0].toUpperCase(),style:const TextStyle(fontSize:34,fontWeight:FontWeight.w800,color:WaColors.burgundy))),Positioned(right:0,bottom:0,child:IconButton.filled(onPressed:busy?null:choose,icon:const Icon(Icons.camera_alt_rounded)))])),const SizedBox(height:12),Center(child:Text('@${text(u['username'])}',style:Theme.of(context).textTheme.bodySmall)),const SizedBox(height:24),TextField(controller:display,maxLength:60,decoration:const InputDecoration(labelText:'Display name')),const SizedBox(height:8),TextField(controller:bio,maxLength:280,minLines:3,maxLines:5,decoration:const InputDecoration(labelText:'Bio',alignLabelWithHint:true)),if(error!=null)WaErrorBanner(error:error!),const SizedBox(height:14),FilledButton(onPressed:busy?null:save,child:Text(busy?'Saving…':'Save profile'))])));}}

class PartnerDetailScreen extends StatelessWidget{const PartnerDetailScreen({super.key});@override Widget build(BuildContext context){final p=AppScope.of(context).partner;return WaScaffold(body:SafeArea(child:Padding(padding:const EdgeInsets.all(22),child:Column(children:[Align(alignment:Alignment.centerLeft,child:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:28),CircleAvatar(radius:58,backgroundColor:WaColors.blushStrong,child:const Icon(Icons.favorite_rounded,size:52,color:WaColors.rose)),const SizedBox(height:16),Text(text(p['displayName'],fallback:'Your partner'),style:Theme.of(context).textTheme.headlineMedium),Text('@${text(p['username'],fallback:'partner')}',style:Theme.of(context).textTheme.bodySmall),const SizedBox(height:8),WaStatusPill(label:boolean(p['online'])?'Online':'Offline',icon:Icons.circle),const SizedBox(height:28),Row(children:[Expanded(child:FilledButton.icon(onPressed:()=>Navigator.pushNamed(context,WaRoutes.sendPing),icon:const Icon(Icons.touch_app_outlined),label:const Text('Ping'))),const SizedBox(width:8),Expanded(child:OutlinedButton.icon(onPressed:()=>Navigator.pushNamed(context,WaRoutes.chat),icon:const Icon(Icons.chat_bubble_outline_rounded),label:const Text('Chat')))]),const SizedBox(height:8),Row(children:[Expanded(child:OutlinedButton.icon(onPressed:()=>Navigator.pushNamed(context,WaRoutes.audioCall),icon:const Icon(Icons.call_outlined),label:const Text('Audio'))),const SizedBox(width:8),Expanded(child:OutlinedButton.icon(onPressed:()=>Navigator.pushNamed(context,WaRoutes.videoCall),icon:const Icon(Icons.videocam_outlined),label:const Text('Video')))]),const Spacer(),WaActionTile(icon:Icons.people_outline_rounded,title:'Shared-space settings',onTap:()=>Navigator.pushNamed(context,WaRoutes.partnerSharedSpace))]))));}}

class RelationshipDetailsScreen extends StatefulWidget{const RelationshipDetailsScreen({super.key});@override State<RelationshipDetailsScreen> createState()=>_RelationshipDetailsScreenState();}
class _RelationshipDetailsScreenState extends State<RelationshipDetailsScreen>{late final name=TextEditingController(text:text(AppScope.read(context).space['name']));late final welcome=TextEditingController(text:text(AppScope.read(context).space['welcomeMessage']));late final label=TextEditingController(text:text(AppScope.read(context).space['relationshipLabel']));late final tagline=TextEditingController(text:text(AppScope.read(context).space['tagline']));bool busy=false;Future<void>save()async{setState(()=>busy=true);try{await AppScope.read(context).api.updateSpace({'name':name.text.trim(),'welcomeMessage':welcome.text.trim(),'relationshipLabel':label.text.trim(),'tagline':tagline.text.trim(),'timezone':DateTime.now().timeZoneName});await AppScope.read(context).refreshBootstrap();if(mounted)waSnack(context,'Shared details updated');}finally{if(mounted)setState(()=>busy=false);}}@override void dispose(){name.dispose();welcome.dispose();label.dispose();tagline.dispose();super.dispose();}@override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:'Relationship',leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:20),TextField(controller:name,decoration:const InputDecoration(labelText:'Space name')),const SizedBox(height:12),TextField(controller:welcome,decoration:const InputDecoration(labelText:'Welcome message')),const SizedBox(height:12),TextField(controller:label,decoration:const InputDecoration(labelText:'Special-day label')),const SizedBox(height:12),TextField(controller:tagline,decoration:const InputDecoration(labelText:'Tagline')),const SizedBox(height:18),FilledButton(onPressed:busy?null:save,child:const Text('Save shared details'))])));}

class PartnerSharedSpaceScreen extends StatefulWidget{const PartnerSharedSpaceScreen({super.key});@override State<PartnerSharedSpaceScreen> createState()=>_PartnerSharedSpaceScreenState();}
class _PartnerSharedSpaceScreenState extends State<PartnerSharedSpaceScreen>{bool absence=false;Map<String,dynamic>?invite;@override Widget build(BuildContext context){final c=AppScope.of(context),hasPartner=c.partner.isNotEmpty;return WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:'Partner & Shared Space',leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:18),WaCard(child:hasPartner?WaActionTile(icon:Icons.favorite_rounded,title:text(c.partner['displayName'],fallback:'Partner connected'),subtitle:'View your partner profile',onTap:()=>Navigator.pushNamed(context,WaRoutes.partnerDetail)):Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const Text('Partner not connected',style:TextStyle(fontWeight:FontWeight.w800)),const SizedBox(height:6),const Text('Create a private invite for your partner.'),const SizedBox(height:12),FilledButton(onPressed:()async{invite=await c.api.createInvite();setState((){});},child:const Text('Create invite')),if(invite!=null)...[const SizedBox(height:10),SelectableText(text(invite!['code']??invite!['inviteCode']),textAlign:TextAlign.center,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w800))]])),const SizedBox(height:12),WaCard(child:SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Absence Mode'),subtitle:const Text('Let your partner know you may be away for a while.'),value:absence,onChanged:(v)async{await c.api.setAbsence(v);setState(()=>absence=v);})),if(hasPartner)...[const SizedBox(height:18),OutlinedButton.icon(style:OutlinedButton.styleFrom(foregroundColor:WaColors.danger),onPressed:()=>Navigator.pushNamed(context,WaRoutes.disconnectLeave),icon:const Icon(Icons.link_off_rounded),label:const Text('Disconnect / Leave flow'))]])));}}

class AppearanceScreen extends StatefulWidget{const AppearanceScreen({super.key});@override State<AppearanceScreen> createState()=>_AppearanceScreenState();}
class _AppearanceScreenState extends State<AppearanceScreen>{double overlay=.28,blur=0,radius=22;String fit='cover';List<Map<String,dynamic>>themes=[];String?selected;@override void initState(){super.initState();Future.microtask(()async{try{themes=await AppScope.read(context).api.themes();if(mounted)setState((){});}catch(_){}});}@override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:'Appearance',subtitle:'Shared theme + your personal app background',leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:18),const WaSectionTitle('Shared theme'),if(themes.isEmpty)const WaCard(child:Text('Theme catalog will appear when the backend returns available themes.'))else Wrap(spacing:8,runSpacing:8,children:themes.map((t)=>ChoiceChip(label:Text(text(t['name'],fallback:'Theme')),selected:selected==text(t['id']),onSelected:(_)=>setState(()=>selected=text(t['id'])))).toList()),const SizedBox(height:18),WaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Card roundness',style:TextStyle(fontWeight:FontWeight.w700)),Slider(value:radius,min:8,max:32,onChanged:(v)=>setState(()=>radius=v)),const Text('Background darkness',style:TextStyle(fontWeight:FontWeight.w700)),Slider(value:overlay,min:0,max:.95,onChanged:(v)=>setState(()=>overlay=v)),const Text('Background blur',style:TextStyle(fontWeight:FontWeight.w700)),Slider(value:blur,min:0,max:40,onChanged:(v)=>setState(()=>blur=v)),DropdownButtonFormField<String>(value:fit,decoration:const InputDecoration(labelText:'Photo fit'),items:['cover','contain','original'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>fit=v??fit))])),const SizedBox(height:14),FilledButton(onPressed:()async{if(selected!=null)await AppScope.read(context).api.applyTheme(themeId:selected!,accent:'#7D1437',radius:radius.round());await AppScope.read(context).api.updateAppearance({'overlay':overlay,'siteBlur':blur,'siteFit':fit});if(context.mounted)waSnack(context,'Appearance saved');},child:const Text('Save appearance'))])));}

class PlansScreen extends StatefulWidget{const PlansScreen({super.key});@override State<PlansScreen> createState()=>_PlansScreenState();}class _PlansScreenState extends State<PlansScreen>{late Future<List<Map<String,dynamic>>>f;@override void initState(){super.initState();f=AppScope.read(context).api.plans();}@override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:'Plans',leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:18),WaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const WaStatusPill(label:'Current',icon:Icons.check_circle_outline_rounded),const SizedBox(height:12),Text('Free',style:Theme.of(context).textTheme.headlineMedium),const Text('Core private WhileAway features included.') ])),const SizedBox(height:12),FutureBuilder<List<Map<String,dynamic>>>(future:f,builder:(context,s){if(!s.hasData)return const LinearProgressIndicator();final plans=s.data!;return Column(children:plans.where((p)=>text(p['name']).toLowerCase()!='free').map((p)=>Padding(padding:const EdgeInsets.only(bottom:10),child:WaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(text(p['name'],fallback:'Together'),style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:5),Text(text(p['description'],fallback:'More shared time and premium appearance options.')),const SizedBox(height:12),OutlinedButton(onPressed:boolean(p['enabled'])?()=>Navigator.pushNamed(context,WaRoutes.checkout,arguments:p):null,child:Text(boolean(p['enabled'])?'Choose plan':'Coming later'))])))).toList());})])));}

class ChangePasswordScreen extends StatefulWidget{const ChangePasswordScreen({super.key});@override State<ChangePasswordScreen> createState()=>_ChangePasswordScreenState();}class _ChangePasswordScreenState extends State<ChangePasswordScreen>{final current=TextEditingController(),next=TextEditingController();bool busy=false;String?error;@override void dispose(){current.dispose();next.dispose();super.dispose();}@override Widget build(BuildContext context)=>_formPage(context,title:'Change password',children:[TextField(controller:current,obscureText:true,decoration:const InputDecoration(labelText:'Current password')),const SizedBox(height:12),TextField(controller:next,obscureText:true,decoration:const InputDecoration(labelText:'New password',helperText:'10+ characters with mixed case and numbers')),if(error!=null)...[const SizedBox(height:12),WaErrorBanner(error:error!)],const SizedBox(height:16),FilledButton(onPressed:busy?null:()async{setState(()=>{busy=true,error=null});try{await AppScope.read(context).api.changePassword(current.text,next.text);if(context.mounted)waSnack(context,'Password updated. Other sessions were revoked.');}on ApiException catch(e){setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}},child:const Text('Update password'))]);}

class RecoveryCodeManagementScreen extends StatefulWidget{const RecoveryCodeManagementScreen({super.key});@override State<RecoveryCodeManagementScreen> createState()=>_RecoveryCodeManagementScreenState();}class _RecoveryCodeManagementScreenState extends State<RecoveryCodeManagementScreen>{final password=TextEditingController();String?code,error;@override void dispose(){password.dispose();super.dispose();}@override Widget build(BuildContext context)=>_formPage(context,title:'Recovery Code',children:[const Text('Replacing your recovery code invalidates the old one. Keep the new code private.'),const SizedBox(height:18),TextField(controller:password,obscureText:true,decoration:const InputDecoration(labelText:'Current password')),const SizedBox(height:14),FilledButton(onPressed:()async{try{final r=await AppScope.read(context).api.regenerateRecoveryCode(password.text);setState(()=>code=text(r['recoveryCode']));}on ApiException catch(e){setState(()=>error=e.message);}},child:const Text('Generate new code')),if(error!=null)...[const SizedBox(height:12),WaErrorBanner(error:error!)],if(code!=null)...[const SizedBox(height:16),WaCard(child:SelectableText(code!,textAlign:TextAlign.center,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800)))] ]);}

class AppLockSettingsScreen extends StatefulWidget {
  const AppLockSettingsScreen({super.key});
  @override
  State<AppLockSettingsScreen> createState() => _AppLockSettingsScreenState();
}

class _AppLockSettingsScreenState extends State<AppLockSettingsScreen> {
  final pin = TextEditingController();
  late int delay = AppScope.read(context).autoLockDelaySeconds;

  @override
  void dispose() {
    pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _formPage(
      context,
      title: 'App Lock',
      children: [
        const Text('App lock is local to this device. Your account password remains separate.'),
        const SizedBox(height: 18),
        TextField(
          controller: pin,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 8,
          decoration: const InputDecoration(labelText: 'Create / replace app PIN'),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          value: delay,
          decoration: const InputDecoration(labelText: 'Auto-lock timing'),
          items: const [
            DropdownMenuItem(value: 0, child: Text('Immediately')),
            DropdownMenuItem(value: 60, child: Text('1 minute')),
            DropdownMenuItem(value: 300, child: Text('5 minutes')),
            DropdownMenuItem(value: 900, child: Text('15 minutes')),
          ],
          onChanged: (value) => setState(() => delay = value ?? 0),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () async {
            if (pin.text.length < 4) {
              waSnack(context, 'Use at least 4 digits.');
              return;
            }
            final controller = AppScope.read(context);
            await controller.enableAppLock(pin: pin.text);
            await controller.setAutoLockDelay(delay);
            if (context.mounted) waSnack(context, 'App lock enabled');
          },
          icon: const Icon(Icons.fingerprint_rounded),
          label: const Text('Enable biometric / PIN lock'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () async {
            await AppScope.read(context).disableAppLock();
            if (context.mounted) waSnack(context, 'App lock disabled');
          },
          child: const Text('Disable lock'),
        ),
      ],
    );
  }
}

class DevicesSessionsScreen extends StatefulWidget {
  const DevicesSessionsScreen({super.key});
  @override
  State<DevicesSessionsScreen> createState() => _DevicesSessionsScreenState();
}

class _DevicesSessionsScreenState extends State<DevicesSessionsScreen> {
  late Future<Map<String, dynamic>> future;

  @override
  void initState() {
    super.initState();
    future = AppScope.read(context).api.sessions();
  }

  void reload() => setState(() => future = AppScope.read(context).api.sessions());

  @override
  Widget build(BuildContext context) {
    return WaScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: WaPageHeader(
                title: 'Devices & Sessions',
                leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
              ),
            ),
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: future,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const WaLoading();
                  final items = mapList(snapshot.data!['items'] ?? snapshot.data!['sessions']);
                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      ...items.map(
                        (session) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: WaCard(
                            child: WaActionTile(
                              icon: Icons.phone_android_rounded,
                              title: text(session['label'] ?? session['deviceLabel'], fallback: 'Signed-in device'),
                              subtitle: boolean(session['current'] ?? session['isCurrent'])
                                  ? 'This device'
                                  : text(session['lastSeenAt'], fallback: 'Active session'),
                              trailing: boolean(session['current'] ?? session['isCurrent'])
                                  ? const WaStatusPill(label: 'This device')
                                  : IconButton(
                                      onPressed: () async {
                                        await AppScope.read(context).api.revokeSession(text(session['id']));
                                        reload();
                                      },
                                      icon: const Icon(Icons.logout_rounded),
                                    ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () async {
                          await AppScope.read(context).api.logoutAll(keepCurrent: true);
                          reload();
                        },
                        child: const Text('Sign out all other devices'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationPreferencesScreen extends StatefulWidget{const NotificationPreferencesScreen({super.key});@override State<NotificationPreferencesScreen> createState()=>_NotificationPreferencesScreenState();}class _NotificationPreferencesScreenState extends State<NotificationPreferencesScreen>{Map<String,dynamic>v={'messages':true,'pings':true,'calls':true,'timeCapsules':true,'partnerActivity':true,'hideSensitivePreview':false};bool loaded=false;@override void initState(){super.initState();Future.microtask(()async{try{v={...v,...await AppScope.read(context).api.notificationPreferences()};}catch(_){}if(mounted)setState(()=>loaded=true);});}Future<void>save()async{await AppScope.read(context).api.updateNotificationPreferences(v);if(context.mounted)waSnack(context,'Notification preferences saved');}@override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:'Notifications',leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),if(!loaded)const LinearProgressIndicator(),const SizedBox(height:14),...['messages','pings','calls','timeCapsules','partnerActivity','hideSensitivePreview'].map((key)=>SwitchListTile(value:boolean(v[key]),onChanged:(x)=>setState(()=>v[key]=x),title:Text({'messages':'Chat messages','pings':'Pings','calls':'Calls','timeCapsules':'Time Capsules','partnerActivity':'Partner activity','hideSensitivePreview':'Hide message preview on lock screen'}[key]!))),const SizedBox(height:10),FilledButton(onPressed:save,child:const Text('Save preferences')),const SizedBox(height:10),const Text('Push token registration is ready in the API layer. Firebase client configuration must be supplied per Android/iOS app before FCM delivery can be enabled.',style:TextStyle(fontSize:12,color:WaColors.muted))])));}

class DataExportScreen extends StatefulWidget{const DataExportScreen({super.key});@override State<DataExportScreen> createState()=>_DataExportScreenState();}class _DataExportScreenState extends State<DataExportScreen>{bool busy=false;Future<void>export(bool pdf)async{setState(()=>busy=true);try{final bytes=pdf?await AppScope.read(context).api.exportPdf():await AppScope.read(context).api.exportJson();if(kIsWeb){waSnack(context,'Export received (${bytes.length} bytes). Web saving is handled by the browser integration.');return;}final dir=await getTemporaryDirectory();final file=File('${dir.path}/whileaway_${pdf?'memory_book.pdf':'backup.json'}');await file.writeAsBytes(bytes);await Share.shareXFiles([XFile(file.path)],text:pdf?'WhileAway Memory Book':'WhileAway JSON Backup');}finally{if(mounted)setState(()=>busy=false);}}@override Widget build(BuildContext context)=>_settingsPage(context,'Data & Export',[(Icons.picture_as_pdf_outlined,'Beautiful PDF Memory Book','Generate and share your memory book',WaRoutes.nativeShare,false),(Icons.data_object_rounded,'JSON Backup','Portable data backup',WaRoutes.nativeShare,false),(Icons.storage_outlined,'Storage Usage','Review space storage',WaRoutes.storageBreakdown,false)],footer:Column(children:[FilledButton.icon(onPressed:busy?null:()=>export(true),icon:const Icon(Icons.picture_as_pdf_outlined),label:const Text('Generate PDF Memory Book')),const SizedBox(height:8),OutlinedButton.icon(onPressed:busy?null:()=>export(false),icon:const Icon(Icons.data_object_rounded),label:const Text('Generate JSON Backup'))]));}

Widget _formPage(BuildContext context,{required String title,required List<Widget>children})=>WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:title,leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:20),...children])));
