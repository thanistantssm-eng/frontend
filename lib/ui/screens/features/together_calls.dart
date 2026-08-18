import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../../app/route_names.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/whileaway_theme.dart';
import '../../../core/utils/json_utils.dart';
import '../../../services/webrtc_call_engine.dart';
import '../../../state/app_scope.dart';
import '../../widgets/wa_components.dart';

class TogetherEntryScreen extends StatefulWidget {
  const TogetherEntryScreen({super.key});
  @override
  State<TogetherEntryScreen> createState() => _TogetherEntryScreenState();
}

class _TogetherEntryScreenState extends State<TogetherEntryScreen> {
  late Future<Map<String, dynamic>> future;

  @override
  void initState() {
    super.initState();
    future = AppScope.read(context).api.togetherState();
  }

  @override
  Widget build(BuildContext context) {
    return WaScaffold(
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: future,
          builder: (context, snapshot) {
            if (!snapshot.hasData && !snapshot.hasError) {
              return const WaLoading(label: 'Opening Together…');
            }
            if (snapshot.hasError) {
              return WaEmptyState(
                icon: Icons.cloud_off_rounded,
                title: 'Together is unavailable',
                message: 'Reconnect and try again.',
                actionLabel: 'Retry',
                onAction: () => setState(() {
                  future = AppScope.read(context).api.togetherState();
                }),
              );
            }
            final data = snapshot.data ?? <String, dynamic>{};
            final entitled = !data.containsKey('entitled') || boolean(data['entitled']);
            final media = asMap(data['media']);
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                WaPageHeader(
                  title: 'Together',
                  subtitle: 'Watch or listen, even when you’re apart',
                  leading: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                const SizedBox(height: 20),
                if (!entitled)
                  WaEmptyState(
                    icon: Icons.lock_outline_rounded,
                    title: 'Together is locked',
                    message: 'Your current access does not include this shared-room feature.',
                    actionLabel: 'View plans',
                    onAction: () => Navigator.pushNamed(context, WaRoutes.plans),
                  )
                else if (media.isEmpty)
                  WaCard(
                    child: Column(
                      children: [
                        const Icon(Icons.play_circle_outline_rounded, size: 58, color: WaColors.rose),
                        const SizedBox(height: 14),
                        Text('Start something together', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        const Text('Choose a provider and load a shared video or audio link.', textAlign: TextAlign.center),
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: () => Navigator.pushNamed(context, WaRoutes.providerPicker),
                          child: const Text('Choose provider'),
                        ),
                      ],
                    ),
                  )
                else
                  WaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const WaStatusPill(label: 'Active room', icon: Icons.sync_rounded),
                        const SizedBox(height: 12),
                        Text(text(media['title'], fallback: 'Shared media'), style: Theme.of(context).textTheme.titleLarge),
                        Text(text(media['source']), maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => Navigator.pushNamed(context, WaRoutes.activeTogetherRoom, arguments: data),
                          child: const Text('Open room'),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class ProviderPickerScreen extends StatelessWidget{const ProviderPickerScreen({super.key});@override Widget build(BuildContext context){final providers=[('YouTube',Icons.play_circle_outline_rounded),('YouTube Music',Icons.music_video_outlined),('Spotify',Icons.music_note_rounded),('SoundCloud',Icons.cloud_outlined),('Direct Video',Icons.movie_outlined),('Direct Audio',Icons.audiotrack_rounded)];return WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:'Choose provider',leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:18),WaCard(child:Column(children:providers.map((p)=>WaActionTile(icon:p.$2,title:p.$1,onTap:()=>Navigator.pushNamed(context,WaRoutes.loadSharedMedia,arguments:p.$1))).toList()))])));}}

class LoadSharedMediaScreen extends StatefulWidget{const LoadSharedMediaScreen({super.key,this.provider});final String?provider;@override State<LoadSharedMediaScreen> createState()=>_LoadSharedMediaScreenState();}class _LoadSharedMediaScreenState extends State<LoadSharedMediaScreen>{final url=TextEditingController(),title=TextEditingController();bool busy=false;String?error;@override void dispose(){url.dispose();title.dispose();super.dispose();}Future<void>load()async{if(Uri.tryParse(url.text.trim())?.hasScheme!=true){setState(()=>error='Enter a valid media URL.');return;}setState(()=>{busy=true,error=null});try{final d=await AppScope.read(context).api.setTogetherMedia(source:url.text.trim(),kind=(widget.provider??'').toLowerCase().contains('audio')||['Spotify','SoundCloud','YouTube Music'].contains(widget.provider)?'music':'video',title:title.text.trim().isEmpty?widget.provider:title.text.trim());if(mounted)Navigator.pushReplacementNamed(context,WaRoutes.activeTogetherRoom,arguments:d);}on ApiException catch(e){if(mounted)setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}}@override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:'Load shared media',subtitle:widget.provider??'Provider',leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:20),TextField(controller:url,keyboardType:TextInputType.url,decoration:const InputDecoration(labelText:'URL',hintText:'https://…')),const SizedBox(height:12),TextField(controller:title,decoration:const InputDecoration(labelText:'Room title',hintText:'Friday night together')),if(error!=null)...[const SizedBox(height:12),WaErrorBanner(error:error!)],const SizedBox(height:18),FilledButton(onPressed:busy?null:load,child:Text(busy?'Loading for both…':'Load for both of us'))])));}

class ActiveTogetherRoomScreen extends StatefulWidget{const ActiveTogetherRoomScreen({super.key,this.initial=const{}});final Map<String,dynamic>initial;@override State<ActiveTogetherRoomScreen> createState()=>_ActiveTogetherRoomScreenState();}class _ActiveTogetherRoomScreenState extends State<ActiveTogetherRoomScreen>{Map<String,dynamic>state={};Timer?timer;bool busy=false;@override void initState(){super.initState();state=widget.initial;timer=Timer.periodic(const Duration(seconds:4),(_)=>refresh());}Future<void>refresh()async{try{state=await AppScope.read(context).api.togetherState();if(mounted)setState((){});}catch(_){}}@override void dispose(){timer?.cancel();super.dispose();}Future<void>control(String action)async{setState(()=>busy=true);try{state=await AppScope.read(context).api.controlTogether(action:action);if(mounted)setState((){});}on ApiException catch(e){if(mounted)waSnack(context,e.message);}finally{if(mounted)setState(()=>busy=false);}}@override Widget build(BuildContext context){final media=asMap(state['media']);final playing=boolean(state['isPlaying']??media['isPlaying']);return PopScope(canPop:true,child:WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:'Together Room',subtitle:text(AppScope.of(context).partner['displayName'],fallback:'Your partner'),leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:18),AspectRatio(aspectRatio:16/9,child:Container(decoration:BoxDecoration(color:WaColors.burgundyDark,borderRadius:BorderRadius.circular(22)),child:Stack(alignment:Alignment.center,children:[const Icon(Icons.favorite_rounded,size:64,color:Colors.white24),IconButton.filled(onPressed:busy?null:()=>control(playing?'pause':'play'),iconSize:34,icon:Icon(playing?Icons.pause_rounded:Icons.play_arrow_rounded)),Positioned(left:14,bottom:12,right:14,child:Text(text(media['title'],fallback:'Shared media'),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700),maxLines:1,overflow:TextOverflow.ellipsis))]))),const SizedBox(height:14),WaCard(child:Column(children:[Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[IconButton(onPressed:()=>control('seek-backward'),icon:const Icon(Icons.replay_10_rounded)),IconButton.filled(onPressed:()=>control(playing?'pause':'play'),icon:Icon(playing?Icons.pause_rounded:Icons.play_arrow_rounded)),IconButton(onPressed:()=>control('seek-forward'),icon:const Icon(Icons.forward_10_rounded))]),const Divider(),Row(children:[const Icon(Icons.sync_rounded,color:WaColors.rose),const SizedBox(width:8),const Expanded(child:Text('Playback sync is controlled by the shared room state.')),TextButton(onPressed:()=>control('sync'),child:const Text('Sync now'))])])),const SizedBox(height:12),Row(children:[Expanded(child:OutlinedButton.icon(onPressed:()=>Navigator.pushNamed(context,WaRoutes.audioCall),icon:const Icon(Icons.call_outlined),label:const Text('Audio call'))),const SizedBox(width:8),Expanded(child:OutlinedButton.icon(onPressed:()=>Navigator.pushNamed(context,WaRoutes.videoCall),icon:const Icon(Icons.videocam_outlined),label:const Text('Video call')))]),const SizedBox(height:12),OutlinedButton.icon(style:OutlinedButton.styleFrom(foregroundColor:WaColors.danger),onPressed:()async{if(await waConfirm(context,title:'Stop Together?',message:'This stops the shared room for both of you.')){await control('stop');if(context.mounted)Navigator.pop(context);}},icon:const Icon(Icons.stop_circle_outlined),label:const Text('Stop shared media'))]))));}}

class CallScreen extends StatefulWidget{const CallScreen({super.key,required this.video,this.initial=const{},this.incoming=false});final bool video,incoming;final Map<String,dynamic>initial;@override State<CallScreen> createState()=>_CallScreenState();}
class _CallScreenState extends State<CallScreen>{WebRtcCallEngine?engine;String status='Connecting…';String?error;bool ready=false;Timer?stateTimer;DateTime?connectedAt;
 @override void initState(){super.initState();Future.microtask(init);}
 Future<void>init()async{final c=AppScope.read(context);final e=WebRtcCallEngine(api:c.api,clientId:c.clientId);engine=e;try{await e.initialize(withVideo:widget.video);if(widget.incoming||text(widget.initial['direction'])=='incoming'||text(widget.initial['status'])=='ringing_in'){await e.answer(widget.initial);status='Connected';connectedAt=DateTime.now();}else if(text(widget.initial['id']??widget.initial['callId']).isNotEmpty){e.callId=text(widget.initial['id']??widget.initial['callId']);status='Ringing…';}else{final call=await e.start();e.callId=text(call['id']??call['callId']);status='Ringing…';}ready=true;if(mounted)setState((){});stateTimer=Timer.periodic(const Duration(seconds:2),(_)=>poll());}catch(x){error=x is ApiException?x.message:'Could not start the call. Check camera/microphone permission and connection.';if(mounted)setState((){});}}
 Future<void>poll()async{final e=engine;if(e?.callId==null)return;try{final state=await AppScope.read(context).api.callState(e!.callId!);final s=text(state['status']);if(s=='active'&&connectedAt==null){connectedAt=DateTime.now();status='Connected';final answer=text(state['answerSdp']);if(answer.isNotEmpty)await e.applyRemoteAnswer(answer);}else if(['ended','rejected','missed','declined'].contains(s)){status=s;stateTimer?.cancel();if(mounted)setState((){});}if(mounted)setState((){});}catch(_){status='Reconnecting…';if(mounted)setState((){});}}
 Future<void>end()async{stateTimer?.cancel();await engine?.end();if(mounted)Navigator.pushReplacementNamed(context,WaRoutes.callEnded,arguments:{'status':status,'video':widget.video,'duration':connectedAt==null?0:DateTime.now().difference(connectedAt!).inSeconds});}
 @override void dispose(){stateTimer?.cancel();final e=engine;if(e!=null)unawaited(e.dispose());super.dispose();}
 @override Widget build(BuildContext context){final partner=text(AppScope.of(context).partner['displayName'],fallback:'Your partner');return Scaffold(backgroundColor:WaColors.burgundyDark,body:SafeArea(child:Stack(children:[Positioned.fill(child:widget.video&&ready?RTCVideoView(engine!.remoteRenderer,objectFit:RTCVideoViewObjectFit.RTCVideoViewObjectFitCover):Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[WaColors.burgundyDark,Color(0xFF2C0F1A)])),child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[CircleAvatar(radius:56,backgroundColor:WaColors.blushStrong,child:Text(partner[0].toUpperCase(),style:const TextStyle(color:WaColors.burgundy,fontWeight:FontWeight.w800,fontSize:34))),const SizedBox(height:18),Text(partner,style:const TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w800)),const SizedBox(height:6),Text(error??status,style:TextStyle(color:error==null?Colors.white70:const Color(0xFFFFBFC9)))])))),if(widget.video&&ready)Positioned(right:16,top:18,width:108,height:156,child:ClipRRect(borderRadius:BorderRadius.circular(18),child:RTCVideoView(engine!.localRenderer,mirror:true,objectFit:RTCVideoViewObjectFit.RTCVideoViewObjectFitCover))),Positioned(left:18,right:18,bottom:28,child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.black.withValues(alpha:.3),borderRadius:BorderRadius.circular(28)),child:Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[_callButton(icon:engine?.muted==true?Icons.mic_off_rounded:Icons.mic_rounded,onTap:(){engine?.toggleMute();setState((){});}),if(widget.video)_callButton(icon:engine?.cameraEnabled==false?Icons.videocam_off_rounded:Icons.videocam_rounded,onTap:(){engine?.toggleCamera();setState((){});}),if(widget.video)_callButton(icon:Icons.cameraswitch_rounded,onTap:()=>engine?.flipCamera()),_callButton(icon:Icons.chat_bubble_outline_rounded,onTap:()=>Navigator.pushNamed(context,WaRoutes.chat)),_callButton(icon:Icons.call_end_rounded,bg:WaColors.danger,onTap:end)]))),if(error!=null)Positioned(left:20,right:20,top:20,child:FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('Back')))])));
 }
 Widget _callButton({required IconData icon,required VoidCallback onTap,Color?bg})=>IconButton.filled(style:IconButton.styleFrom(backgroundColor:bg??Colors.white.withValues(alpha:.18),foregroundColor:Colors.white),onPressed:onTap,icon:Icon(icon));
}

class IncomingCallScreen extends StatelessWidget{const IncomingCallScreen({super.key,this.call=const{}});final Map<String,dynamic>call;@override Widget build(BuildContext context){final video=text(call['kind'])=='video';return Scaffold(backgroundColor:WaColors.burgundyDark,body:SafeArea(child:Padding(padding:const EdgeInsets.all(28),child:Column(children:[const Spacer(),const CircleAvatar(radius:62,backgroundColor:WaColors.blushStrong,child:Icon(Icons.favorite_rounded,size:58,color:WaColors.rose)),const SizedBox(height:20),Text(text(AppScope.of(context).partner['displayName'],fallback:'Your partner'),style:const TextStyle(color:Colors.white,fontSize:28,fontWeight:FontWeight.w800)),const SizedBox(height:8),Text('Incoming ${video?'video':'audio'} call',style:const TextStyle(color:Colors.white70)),const Spacer(),Row(children:[Expanded(child:FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:WaColors.danger),onPressed:()async{final id=text(call['id']??call['callId']);if(id.isNotEmpty)await AppScope.read(context).api.rejectCall(id);if(context.mounted)Navigator.pop(context);},icon:const Icon(Icons.call_end_rounded),label:const Text('Decline'))),const SizedBox(width:18),Expanded(child:FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:WaColors.success),onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>CallScreen(video:video,initial:call,incoming:true))),icon:const Icon(Icons.call_rounded),label:const Text('Answer')))]),const SizedBox(height:26)]))));}}

class CallEndedScreen extends StatelessWidget{const CallEndedScreen({super.key,this.data=const{}});final Map<String,dynamic>data;@override Widget build(BuildContext context){final duration=integer(data['duration']);return WaScaffold(body:Center(child:Padding(padding:const EdgeInsets.all(26),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.call_end_rounded,size:62,color:WaColors.rose),const SizedBox(height:18),Text('Call ended',style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:6),Text(duration>0?'${duration~/60}m ${duration%60}s':'${text(data['status'],fallback:'Done')}',style:Theme.of(context).textTheme.bodySmall),const SizedBox(height:24),FilledButton(onPressed:()=>Navigator.pushReplacementNamed(context,boolean(data['video'])?WaRoutes.videoCall:WaRoutes.audioCall),child:const Text('Call back')),const SizedBox(height:8),OutlinedButton(onPressed:()=>Navigator.pushReplacementNamed(context,WaRoutes.chat),child:const Text('Send message')),TextButton(onPressed:()=>Navigator.popUntil(context,(r)=>r.isFirst),child:const Text('Done'))]))));}}

class LoveStudioScreen extends StatefulWidget{const LoveStudioScreen({super.key});@override State<LoveStudioScreen> createState()=>_LoveStudioScreenState();}class _LoveStudioScreenState extends State<LoveStudioScreen>{String tab='Filters',selected='None';@override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:'Love Studio',leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close_rounded))),const SizedBox(height:18),SegmentedButton<String>(segments:['Filters','Effects','Backgrounds'].map((v)=>ButtonSegment(value:v,label:Text(v))).toList(),selected:{tab},onSelectionChanged:(s)=>setState(()=>tab=s.first)),const SizedBox(height:18),Wrap(spacing:10,runSpacing:10,children:['None','Warm','Soft','Rose','Hearts','Glow','Blur'].map((v)=>ChoiceChip(label:Text(v),selected:selected==v,onSelected:(_)=>setState(()=>selected=v))).toList()),const SizedBox(height:26),FilledButton(onPressed:(){Navigator.pop(context,{'tab':tab,'effect':selected});},child:const Text('Apply')),TextButton(onPressed:()=>setState(()=>selected='None'),child:const Text('Reset'))])));}
