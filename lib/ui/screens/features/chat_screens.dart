import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/route_names.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/whileaway_theme.dart';
import '../../../core/utils/json_utils.dart';
import '../../../state/app_scope.dart';
import '../../widgets/wa_components.dart';
import 'ping_notifications.dart';

class ChatScreen extends StatefulWidget{const ChatScreen({super.key});@override State<ChatScreen> createState()=>_ChatScreenState();}
class _ChatScreenState extends State<ChatScreen>{late Future<Map<String,dynamic>>future;final composer=TextEditingController();final scroll=ScrollController();Timer?refreshTimer;bool sending=false;Map<String,dynamic>?replyTo;
 @override void initState(){super.initState();future=_load();refreshTimer=Timer.periodic(const Duration(seconds:5),(_){if(mounted)setState(()=>future=_load());});}
 Future<Map<String,dynamic>>_load()=>AppScope.read(context).api.messages(limit:50);@override void dispose(){composer.dispose();scroll.dispose();refreshTimer?.cancel();super.dispose();}
 Future<void>send()async{final body=composer.text.trim();if(body.isEmpty)return;setState(()=>sending=true);try{await AppScope.read(context).api.sendMessage(body:body,replyToId:text(replyTo?['id']),clientMessageId:'flutter_${DateTime.now().microsecondsSinceEpoch}');composer.clear();replyTo=null;future=_load();if(mounted)setState((){});}on ApiException catch(e){if(mounted)waSnack(context,e.message);}finally{if(mounted)setState(()=>sending=false);}}
 Future<void>startCall(String kind)async{try{final call=await AppScope.read(context).api.startCall(kind:kind,clientId:AppScope.read(context).clientId);if(mounted)Navigator.pushNamed(context,kind=='video'?WaRoutes.videoCall:WaRoutes.audioCall,arguments:call);}on ApiException catch(e){if(mounted)waSnack(context,e.message);}}
 @override Widget build(BuildContext context){final c=AppScope.of(context);final partner=c.partner;return WaScaffold(body:SafeArea(child:Column(children:[Container(padding:const EdgeInsets.fromLTRB(14,8,10,9),decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:WaColors.line))),child:Row(children:[InkWell(onTap:()=>Navigator.pushNamed(context,WaRoutes.partnerDetail),child:CircleAvatar(backgroundColor:WaColors.blushStrong,child:Text(text(partner['displayName'],fallback:'P')[0].toUpperCase(),style:const TextStyle(color:WaColors.burgundy,fontWeight:FontWeight.w800)))),const SizedBox(width:10),Expanded(child:InkWell(onTap:()=>Navigator.pushNamed(context,WaRoutes.partnerDetail),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(text(partner['displayName'],fallback:'Your partner'),style:const TextStyle(fontWeight:FontWeight.w800)),Text(boolean(partner['online'])?'Online':'Private chat',style:Theme.of(context).textTheme.bodySmall)]))),IconButton(onPressed:()=>showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Colors.transparent,builder:(_)=>const SendPingSheet()),icon:const Icon(Icons.touch_app_outlined)),IconButton(onPressed:()=>startCall('audio'),icon:const Icon(Icons.call_outlined)),IconButton(onPressed:()=>startCall('video'),icon:const Icon(Icons.videocam_outlined)),IconButton(onPressed:()=>Navigator.pushNamed(context,WaRoutes.chatSearch),icon:const Icon(Icons.search_rounded))])),
 Expanded(child:FutureBuilder<Map<String,dynamic>>(future:future,builder:(context,s){if(!s.hasData&&!s.hasError)return const WaLoading(label:'Opening your chat…');if(s.hasError)return WaEmptyState(icon:Icons.cloud_off_rounded,title:'Chat is reconnecting',message:'Messages are kept safe. Retry when your connection returns.',actionLabel:'Retry',onAction:()=>setState(()=>future=_load()));final items=mapList(s.data!['items']??s.data!['messages']);if(items.isEmpty)return WaEmptyState(icon:Icons.chat_bubble_outline_rounded,title:'Say hello',message:'Your private conversation starts here.',actionLabel:'Write a message',onAction:()=>FocusScope.of(context).nextFocus());return ListView.builder(controller:scroll,reverse:true,padding:const EdgeInsets.symmetric(horizontal:14,vertical:14),itemCount:items.length,itemBuilder:(context,i){final m=items[items.length-1-i];final mine=boolean(m['isMine'])||text(m['authorId']??m['userId'])==text(c.user['id']);return _Bubble(message:m,mine:mine,onReply:()=>setState(()=>replyTo=m),onDelete:mine?()async{if(await waConfirm(context,title:'Delete message?',message:'This message will be removed.',destructive:true)){await c.api.deleteMessage(text(m['id']));setState(()=>future=_load());}}:null,onReact:(emoji)async{await c.api.reactMessage(text(m['id']),emoji);});});})),
 if(replyTo!=null)Container(padding:const EdgeInsets.fromLTRB(16,8,8,6),color:WaColors.blush,child:Row(children:[const Icon(Icons.reply_rounded,size:18,color:WaColors.burgundy),const SizedBox(width:8),Expanded(child:Text('Replying to ${text(replyTo!['body'],fallback:'message')}',maxLines:1,overflow:TextOverflow.ellipsis)),IconButton(onPressed:()=>setState(()=>replyTo=null),icon:const Icon(Icons.close_rounded,size:18))])),
 Container(padding:EdgeInsets.fromLTRB(12,8,12,8+MediaQuery.of(context).padding.bottom),decoration:const BoxDecoration(color:WaColors.ivory,border:Border(top:BorderSide(color:WaColors.line))),child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:[IconButton(onPressed:()=>Navigator.pushNamed(context,WaRoutes.attachmentSheet),icon:const Icon(Icons.add_circle_outline_rounded)),Expanded(child:TextField(controller:composer,minLines:1,maxLines:5,onSubmitted:(_)=>send(),decoration:const InputDecoration(hintText:'Message your person…',counterText:''))),const SizedBox(width:7),IconButton(onPressed:()=>Navigator.pushNamed(context,WaRoutes.voiceRecording),icon:const Icon(Icons.mic_none_rounded)),IconButton.filled(onPressed:sending?null:send,icon:Icon(sending?Icons.hourglass_top_rounded:Icons.send_rounded))]))])));
 }
}

class _Bubble extends StatelessWidget{const _Bubble({required this.message,required this.mine,required this.onReply,required this.onReact,this.onDelete});final Map<String,dynamic>message;final bool mine;final VoidCallback onReply;final VoidCallback?onDelete;final ValueChanged<String>onReact;@override Widget build(BuildContext context)=>Align(alignment:mine?Alignment.centerRight:Alignment.centerLeft,child:GestureDetector(onLongPress:()=>showModalBottomSheet(context:context,builder:(ctx)=>SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:[ListTile(leading:const Icon(Icons.reply_rounded),title:const Text('Reply'),onTap:(){Navigator.pop(ctx);onReply();}),ListTile(leading:const Icon(Icons.favorite_border_rounded),title:const Text('React'),onTap:(){Navigator.pop(ctx);showDialog(context:context,builder:(d)=>AlertDialog(content:Wrap(spacing:12,children:['❤️','🥹','✨','🫶'].map((e)=>InkWell(onTap:(){Navigator.pop(d);onReact(e);},child:Text(e,style:const TextStyle(fontSize:28)))).toList())));}),if(onDelete!=null)ListTile(leading:const Icon(Icons.delete_outline_rounded,color:WaColors.danger),title:const Text('Delete',style:TextStyle(color:WaColors.danger)),onTap:(){Navigator.pop(ctx);onDelete!();})]))),onHorizontalDragEnd:(_)=>onReply(),child:Container(constraints:BoxConstraints(maxWidth:MediaQuery.of(context).size.width*.76),margin:const EdgeInsets.symmetric(vertical:4),padding:const EdgeInsets.fromLTRB(14,10,14,8),decoration:BoxDecoration(color:mine?WaColors.burgundy:Colors.white.withValues(alpha:.85),borderRadius:BorderRadius.only(topLeft:const Radius.circular(18),topRight:const Radius.circular(18),bottomLeft:Radius.circular(mine?18:4),bottomRight:Radius.circular(mine?4:18)),border:mine?null:Border.all(color:WaColors.line)),child:Column(crossAxisAlignment:CrossAxisAlignment.end,children:[if(asMap(message['replyTo']).isNotEmpty)Container(width:double.infinity,padding:const EdgeInsets.all(8),margin:const EdgeInsets.only(bottom:7),decoration:BoxDecoration(color:(mine?Colors.white:WaColors.blush).withValues(alpha:.15),borderRadius:BorderRadius.circular(9)),child:Text(text(asMap(message['replyTo'])['body']),maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:11,color:mine?Colors.white70:WaColors.muted))),Text(text(message['body'],fallback:'Attachment'),style:TextStyle(color:mine?Colors.white:WaColors.ink,height:1.35)),const SizedBox(height:4),Text(_time(text(message['createdAt'])),style:TextStyle(fontSize:9,color:mine?Colors.white60:WaColors.muted))]))));
 String _time(String raw){final d=DateTime.tryParse(raw);if(d==null)return '';final l=d.toLocal();return '${l.hour.toString().padLeft(2,'0')}:${l.minute.toString().padLeft(2,'0')}';}}

class ChatSearchScreen extends StatefulWidget {
  const ChatSearchScreen({super.key});
  @override
  State<ChatSearchScreen> createState() => _ChatSearchScreenState();
}

class _ChatSearchScreenState extends State<ChatSearchScreen> {
  final q = TextEditingController();
  List<Map<String, dynamic>> items = [];
  bool busy = false;

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  Future<void> search() async {
    if (q.text.trim().isEmpty) {
      setState(() => items = []);
      return;
    }
    setState(() => busy = true);
    try {
      final data = await AppScope.read(context).api.searchMessages(q.text.trim());
      items = mapList(data['items'] ?? data['messages']);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WaScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
                  Expanded(
                    child: TextField(
                      controller: q,
                      autofocus: true,
                      onChanged: (_) => search(),
                      decoration: const InputDecoration(hintText: 'Search your chat…'),
                    ),
                  ),
                ],
              ),
            ),
            if (busy) const LinearProgressIndicator(),
            Expanded(
              child: items.isEmpty
                  ? WaEmptyState(
                      icon: Icons.manage_search_rounded,
                      title: q.text.isEmpty ? 'Search messages' : 'Nothing found',
                      message: q.text.isEmpty ? 'Find words from your private conversation.' : 'Try a different phrase.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, i) => ListTile(
                        leading: const Icon(Icons.chat_bubble_outline_rounded, color: WaColors.rose),
                        title: Text(text(items[i]['body']), maxLines: 2, overflow: TextOverflow.ellipsis),
                        onTap: () => Navigator.pop(context, items[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class VoiceRecordingScreen extends StatefulWidget{const VoiceRecordingScreen({super.key});@override State<VoiceRecordingScreen> createState()=>_VoiceRecordingScreenState();}class _VoiceRecordingScreenState extends State<VoiceRecordingScreen>{int seconds=0;Timer?timer;bool recording=false;void toggle(){if(recording){timer?.cancel();setState(()=>recording=false);Navigator.pushReplacementNamed(context,WaRoutes.voicePreview,arguments:{'duration':seconds});}else{setState(()=>recording=true);timer=Timer.periodic(const Duration(seconds:1),(_)=>setState(()=>seconds++));}}@override void dispose(){timer?.cancel();super.dispose();}@override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:Column(children:[Align(alignment:Alignment.centerLeft,child:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close_rounded))),const Spacer(),Icon(recording?Icons.graphic_eq_rounded:Icons.mic_none_rounded,size:72,color:WaColors.rose),const SizedBox(height:20),Text('${seconds~/60}:${(seconds%60).toString().padLeft(2,'0')}',style:Theme.of(context).textTheme.headlineLarge),const SizedBox(height:8),Text(recording?'Recording…':'Tap to record a voice note'),const SizedBox(height:30),FloatingActionButton.large(onPressed:toggle,child:Icon(recording?Icons.stop_rounded:Icons.mic_rounded)),const Spacer(),const Text('Microphone permission is requested by the platform when needed.'),const SizedBox(height:28)])));}
