import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../app/route_names.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/whileaway_theme.dart';
import '../../../core/utils/json_utils.dart';
import '../../../services/media_upload_service.dart';
import '../../../state/app_scope.dart';
import '../../widgets/wa_components.dart';

const _memoryTypes = ['moment', 'letter', 'love_note', 'promise', 'milestone', 'time_capsule'];

class CreateTypeSheet extends StatelessWidget {
  const CreateTypeSheet({super.key});
  @override Widget build(BuildContext context)=>Container(
    decoration:const BoxDecoration(color:WaColors.ivory,borderRadius:BorderRadius.vertical(top:Radius.circular(28))),
    padding:EdgeInsets.fromLTRB(20,18,20,MediaQuery.of(context).padding.bottom+24),
    child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      Center(child:Container(width:42,height:4,decoration:BoxDecoration(color:WaColors.line,borderRadius:BorderRadius.circular(99)))),const SizedBox(height:18),Text('Save something for us',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:14),
      ...[
        ('moment','Moment',Icons.photo_camera_back_outlined),('letter','Letter',Icons.mail_outline_rounded),('love_note','Love note',Icons.favorite_border_rounded),('promise','Promise',Icons.handshake_outlined),('milestone','Milestone',Icons.flag_outlined),('time_capsule','Time capsule',Icons.lock_clock_outlined)
      ].map((e)=>WaActionTile(icon:e.$3,title:e.$2,onTap:(){Navigator.pop(context);Navigator.pushNamed(context,WaRoutes.memoryComposer,arguments:{'type':e.$1});})),
    ]));
}

class MemoriesScreen extends StatefulWidget { const MemoriesScreen({super.key}); @override State<MemoriesScreen> createState()=>_MemoriesScreenState(); }
class _MemoriesScreenState extends State<MemoriesScreen>{late Future<Map<String,dynamic>> future;bool gallery=false;Map<String,String> filters={};@override void initState(){super.initState();future=_load();}Future<Map<String,dynamic>> _load()=>AppScope.read(context).api.memories(query:filters);void reload(){setState(()=>future=_load());}
 @override Widget build(BuildContext context)=>WaScaffold(body:Column(children:[SafeArea(bottom:false,child:Padding(padding:const EdgeInsets.fromLTRB(20,12,14,8),child:WaPageHeader(title:'Memories',subtitle:'All the little things worth keeping',trailing:Row(mainAxisSize:MainAxisSize.min,children:[IconButton(onPressed:()=>Navigator.pushNamed(context,WaRoutes.memorySearch),icon:const Icon(Icons.search_rounded)),IconButton(onPressed:()async{final result=await showModalBottomSheet<Map<String,String>>(context:context,isScrollControlled:true,backgroundColor:Colors.transparent,builder:(_)=>MemoryFilterSheet(initial:filters));if(result!=null){filters=result;reload();}},icon:Badge(isLabelVisible:filters.isNotEmpty,child:const Icon(Icons.tune_rounded)))])))),
   Padding(padding:const EdgeInsets.symmetric(horizontal:20),child:Row(children:[ChoiceChip(label:const Text('Timeline'),selected:!gallery,onSelected:(_)=>setState(()=>gallery=false)),const SizedBox(width:8),ChoiceChip(label:const Text('Gallery'),selected:gallery,onSelected:(_)=>setState(()=>gallery=true)),const Spacer(),TextButton(onPressed:()=>Navigator.pushNamed(context,WaRoutes.drafts),child:const Text('Drafts'))])),
   Expanded(child:FutureBuilder<Map<String,dynamic>>(future:future,builder:(context,snap){if(snap.connectionState!=ConnectionState.done)return const WaLoading(label:'Loading memories…');if(snap.hasError)return WaEmptyState(icon:Icons.cloud_off_rounded,title:'Couldn’t load memories',message:'Your space is still safe.',actionLabel:'Retry',onAction:reload);final data=snap.data??{};final items=mapList(data['items']??data['memories']??data['data']);if(items.isEmpty)return WaEmptyState(icon:Icons.auto_stories_outlined,title:'No memories yet',message:'Save your first moment, letter, promise or time capsule.',actionLabel:'Save your first moment',onAction:()=>Navigator.pushNamed(context,WaRoutes.memoryComposer));return RefreshIndicator(onRefresh:()async{reload();await future;},child:gallery?_Gallery(items:items):_Timeline(items:items));})),
 ]),floatingActionButton:FloatingActionButton(onPressed:()=>showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Colors.transparent,builder:(_)=>const CreateTypeSheet()),child:const Icon(Icons.add_rounded)));
}

class _Timeline extends StatelessWidget{const _Timeline({required this.items});final List<Map<String,dynamic>>items;@override Widget build(BuildContext context)=>ListView.separated(padding:const EdgeInsets.fromLTRB(20,14,20,100),itemCount:items.length,separatorBuilder:(_,__)=>const SizedBox(height:12),itemBuilder:(context,i){final m=items[i];final locked=boolean(m['locked'])||text(m['state'])=='locked';return WaCard(onTap:()=>Navigator.pushNamed(context,locked?WaRoutes.lockedCapsule:WaRoutes.memoryDetail,arguments:m),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(width:58,height:66,decoration:BoxDecoration(color:WaColors.blush,borderRadius:BorderRadius.circular(16)),child:Icon(locked?Icons.lock_clock_rounded:_typeIcon(text(m['type'])),color:WaColors.rose)),const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:Text(text(m['title'],fallback:_typeLabel(text(m['type']))),style:Theme.of(context).textTheme.titleMedium)),if(boolean(m['isHighlight']))const Icon(Icons.star_rounded,color:WaColors.rose,size:18)]),const SizedBox(height:5),Text(locked?'Opens ${_date(text(m['unlockAt']))}':text(m['body'],fallback:'A moment you saved together.'),maxLines:2,overflow:TextOverflow.ellipsis,style:Theme.of(context).textTheme.bodySmall),const SizedBox(height:8),Text(_date(text(m['occurredAt']??m['createdAt'])),style:Theme.of(context).textTheme.bodySmall)]))]));});}
class _Gallery extends StatelessWidget{const _Gallery({required this.items});final List<Map<String,dynamic>>items;@override Widget build(BuildContext context)=>GridView.builder(padding:const EdgeInsets.fromLTRB(20,14,20,100),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,crossAxisSpacing:10,mainAxisSpacing:10,childAspectRatio:.86),itemCount:items.length,itemBuilder:(context,i){final m=items[i];return WaCard(onTap:()=>Navigator.pushNamed(context,WaRoutes.memoryDetail,arguments:m),padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:Container(width:double.infinity,decoration:BoxDecoration(color:WaColors.blush,borderRadius:BorderRadius.circular(15)),child:Icon(_typeIcon(text(m['type'])),size:38,color:WaColors.rose))),const SizedBox(height:10),Text(text(m['title'],fallback:_typeLabel(text(m['type']))),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w700)),Text(_date(text(m['occurredAt']??m['createdAt'])),style:Theme.of(context).textTheme.bodySmall)]));});}

class MemorySearchScreen extends StatefulWidget {
  const MemorySearchScreen({super.key});
  @override
  State<MemorySearchScreen> createState() => _MemorySearchScreenState();
}

class _MemorySearchScreenState extends State<MemorySearchScreen> {
  final q = TextEditingController();
  List<Map<String, dynamic>> items = [];
  bool busy = false;

  Future<void> search() async {
    if (q.text.trim().isEmpty) {
      setState(() => items = []);
      return;
    }
    setState(() => busy = true);
    try {
      final data = await AppScope.read(context).api.memories(query: {'q': q.text.trim()});
      items = mapList(data['items'] ?? data['memories']);
    } catch (_) {
      items = [];
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WaScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
                  Expanded(
                    child: TextField(
                      controller: q,
                      autofocus: true,
                      onChanged: (_) => search(),
                      decoration: const InputDecoration(hintText: 'Search memories…', prefixIcon: Icon(Icons.search_rounded)),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      q.clear();
                      setState(() => items = []);
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            if (busy) const LinearProgressIndicator(),
            Expanded(
              child: items.isEmpty
                  ? WaEmptyState(
                      icon: Icons.search_rounded,
                      title: q.text.isEmpty ? 'Find a memory' : 'No results',
                      message: q.text.isEmpty ? 'Search titles, words or tags.' : 'Try another word or adjust filters.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) => WaCard(
                        onTap: () => Navigator.pushNamed(context, WaRoutes.memoryDetail, arguments: items[i]),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(_typeIcon(text(items[i]['type'])), color: WaColors.rose),
                          title: Text(text(items[i]['title'], fallback: 'Memory')),
                          subtitle: Text(text(items[i]['body']), maxLines: 1, overflow: TextOverflow.ellipsis),
                          trailing: const Icon(Icons.chevron_right_rounded),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class MemoryFilterSheet extends StatefulWidget{const MemoryFilterSheet({super.key,this.initial=const{}});final Map<String,String>initial;@override State<MemoryFilterSheet> createState()=>_MemoryFilterSheetState();}
class _MemoryFilterSheetState extends State<MemoryFilterSheet>{late String author=widget.initial['author']??'both';String? type;bool highlight=false;@override void initState(){super.initState();type=widget.initial['type'];highlight=widget.initial['highlight']=='true';}@override Widget build(BuildContext context)=>Container(decoration:const BoxDecoration(color:WaColors.ivory,borderRadius:BorderRadius.vertical(top:Radius.circular(28))),padding:EdgeInsets.fromLTRB(20,18,20,MediaQuery.of(context).padding.bottom+24),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[Center(child:Container(width:42,height:4,color:WaColors.line)),const SizedBox(height:18),Text('Filter memories',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:14),const Text('Author'),Wrap(spacing:8,children:['both','me','partner'].map((v)=>ChoiceChip(label:Text(v[0].toUpperCase()+v.substring(1)),selected:author==v,onSelected:(_)=>setState(()=>author=v))).toList()),const SizedBox(height:14),const Text('Type'),DropdownButtonFormField<String>(value:type,items:[const DropdownMenuItem<String>(value:null,child:Text('All types')),..._memoryTypes.map((v)=>DropdownMenuItem(value:v,child:Text(_typeLabel(v))))],onChanged:(v)=>setState(()=>type=v)),SwitchListTile(contentPadding:EdgeInsets.zero,value:highlight,onChanged:(v)=>setState(()=>highlight=v),title:const Text('Highlights only')),const SizedBox(height:8),Row(children:[Expanded(child:OutlinedButton(onPressed:()=>Navigator.pop(context,<String,String>{}),child:const Text('Reset'))),const SizedBox(width:10),Expanded(child:FilledButton(onPressed:()=>Navigator.pop(context,<String,String>{if(author!='both')'author':author,if(type!=null)'type':type!,if(highlight)'highlight':'true'}),child:const Text('Apply')))])]));}

class MemoryComposerScreen extends StatefulWidget{const MemoryComposerScreen({super.key,this.initial=const{}});final Map<String,dynamic>initial;@override State<MemoryComposerScreen> createState()=>_MemoryComposerScreenState();}
class _MemoryComposerScreenState extends State<MemoryComposerScreen>{late final title=TextEditingController(text:text(widget.initial['title']));late final body=TextEditingController(text:text(widget.initial['body']));late String type=text(widget.initial['type'],fallback:'moment');String mood='',category='';DateTime occurred=DateTime.now(); DateTime? unlockAt;bool highlight=false,notify=true,busy=false,dirty=false;String? error;final mediaIds=<String>[];final picker=ImagePicker();
 @override void initState(){super.initState();highlight=boolean(widget.initial['isHighlight']);notify=widget.initial.containsKey('notifyPartner')?boolean(widget.initial['notifyPartner']):true;final d=DateTime.tryParse(text(widget.initial['occurredAt']));if(d!=null)occurred=d;final u=DateTime.tryParse(text(widget.initial['unlockAt']));unlockAt=u;title.addListener(_mark);body.addListener(_mark);}
 void _mark(){dirty=true;} @override void dispose(){title.dispose();body.dispose();super.dispose();}
 Future<void> addPhoto()async{final x=await picker.pickImage(source:ImageSource.gallery,imageQuality:88);if(x==null)return;setState(()=>busy=true);try{final Uint8List bytes=await x.readAsBytes();final ext=x.name.toLowerCase();final mime=ext.endsWith('.png')?'image/png':ext.endsWith('.webp')?'image/webp':'image/jpeg';final result=await MediaUploadService(AppScope.read(context).api).upload(bytes:bytes,fileName:x.name,mimeType:mime,purpose:'memory');mediaIds.add(result.id);dirty=true;if(mounted)waSnack(context,'Photo attached privately');}on ApiException catch(e){if(mounted)setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}}
 Future<void> publish({bool draft=false})async{if(!draft&&title.text.trim().isEmpty&&body.text.trim().isEmpty){setState(()=>error='Add a title or message before publishing.');return;}if(type=='time_capsule'&&!draft&&unlockAt==null){setState(()=>error='Choose when this time capsule should unlock.');return;}setState(()=>{busy=true,error=null});final payload=<String,dynamic>{'title':title.text.trim(),'body':body.text.trim(),'type':type,'occurredAt':occurred.toUtc().toIso8601String(),'isHighlight':highlight,'notifyPartner':notify,'status':draft?'draft':'published',if(mood.isNotEmpty)'mood':mood,if(category.isNotEmpty)'category':category,if(type=='time_capsule'&&unlockAt!=null)'unlockAt':unlockAt!.toUtc().toIso8601String(),if(mediaIds.isNotEmpty)'mediaIds':mediaIds};try{final id=text(widget.initial['id']);final saved=id.isEmpty?await AppScope.read(context).api.createMemory(payload):await AppScope.read(context).api.updateMemory(id,payload);dirty=false;if(mounted){waSnack(context,draft?'Draft saved':'Memory saved ❤️');Navigator.pushReplacementNamed(context,WaRoutes.memoryDetail,arguments:saved);}}on ApiException catch(e){if(mounted)setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}}
 Future<bool> canLeave()async{if(!dirty)return true;final choice=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Keep your changes?'),content:const Text('Save this as a draft, discard it, or keep editing.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,'keep'),child:const Text('Keep editing')),TextButton(onPressed:()=>Navigator.pop(ctx,'discard'),child:const Text('Discard')),FilledButton(onPressed:()=>Navigator.pop(ctx,'draft'),child:const Text('Save draft'))]));if(choice=='draft'){await publish(draft:true);return false;}return choice=='discard';}
 @override Widget build(BuildContext context)=>PopScope(canPop:false,onPopInvokedWithResult:(didPop,result)async{if(didPop)return;if(await canLeave()&&context.mounted)Navigator.pop(context);},child:WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.fromLTRB(20,10,20,34),children:[Row(children:[IconButton(onPressed:()async{if(await canLeave()&&context.mounted)Navigator.pop(context);},icon:const Icon(Icons.close_rounded)),const Spacer(),TextButton(onPressed:busy?null:()=>publish(draft:true),child:const Text('Save draft')),const SizedBox(width:6),FilledButton(onPressed:busy?null:()=>publish(),style:FilledButton.styleFrom(minimumSize:const Size(90,44)),child:const Text('Publish'))]),const SizedBox(height:12),DropdownButtonFormField<String>(value:type,decoration:const InputDecoration(labelText:'Memory type'),items:_memoryTypes.map((v)=>DropdownMenuItem(value:v,child:Text(_typeLabel(v)))).toList(),onChanged:(v)=>setState(()=>type=v??type)),const SizedBox(height:12),TextField(controller:title,maxLength:120,decoration:const InputDecoration(labelText:'Title',hintText:'Give this moment a name')),const SizedBox(height:8),TextField(controller:body,minLines:6,maxLines:12,maxLength:5000,decoration:const InputDecoration(labelText:'What happened?',alignLabelWithHint:true)),const SizedBox(height:8),Row(children:[Expanded(child:DropdownButtonFormField<String>(value:mood.isEmpty?null:mood,decoration:const InputDecoration(labelText:'Mood'),items:['happy','loved','grateful','missing_you','excited','calm'].map((v)=>DropdownMenuItem(value:v,child:Text(v.replaceAll('_',' ')))).toList(),onChanged:(v)=>setState(()=>mood=v??''))),const SizedBox(width:10),Expanded(child:TextField(onChanged:(v)=>category=v,decoration:const InputDecoration(labelText:'Category')))]),const SizedBox(height:12),WaCard(child:Column(children:[ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.calendar_month_rounded,color:WaColors.rose),title:const Text('Occurred at'),subtitle:Text(DateFormat('MMM d, yyyy • h:mm a').format(occurred)),onTap:()async{final d=await showDatePicker(context:context,firstDate:DateTime(1970),lastDate:DateTime.now().add(const Duration(days:1)),initialDate:occurred);if(d!=null)setState(()=>occurred=DateTime(d.year,d.month,d.day,occurred.hour,occurred.minute));}),if(type=='time_capsule')ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.lock_clock_rounded,color:WaColors.rose),title:const Text('Unlock date & time'),subtitle:Text(unlockAt==null?'Required for a time capsule':DateFormat('MMM d, yyyy • h:mm a').format(unlockAt!)),onTap:()async{final d=await showDatePicker(context:context,firstDate:DateTime.now(),lastDate:DateTime.now().add(const Duration(days:3650)),initialDate:unlockAt??DateTime.now().add(const Duration(days:7)));if(d!=null)setState(()=>unlockAt=d);}),SwitchListTile(contentPadding:EdgeInsets.zero,value:highlight,onChanged:(v)=>setState(()=>highlight=v),title:const Text('Highlight this memory')),SwitchListTile(contentPadding:EdgeInsets.zero,value:notify,onChanged:(v)=>setState(()=>notify=v),title:const Text('Notify partner'))])),const SizedBox(height:12),OutlinedButton.icon(onPressed:busy?null:addPhoto,icon:const Icon(Icons.add_photo_alternate_outlined),label:Text(mediaIds.isEmpty?'Add photo':'${mediaIds.length} photo${mediaIds.length==1?'':'s'} attached')),if(busy)...[const SizedBox(height:12),const LinearProgressIndicator()],if(error!=null)...[const SizedBox(height:12),WaErrorBanner(error:error!)]]))));}

class DraftsScreen extends StatefulWidget{const DraftsScreen({super.key});@override State<DraftsScreen> createState()=>_DraftsScreenState();}class _DraftsScreenState extends State<DraftsScreen>{late Future<Map<String,dynamic>>f;@override void initState(){super.initState();f=AppScope.read(context).api.memories(query:{'status':'draft'});}@override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:Column(children:[Padding(padding:const EdgeInsets.all(16),child:WaPageHeader(title:'Drafts',leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded)))),Expanded(child:FutureBuilder<Map<String,dynamic>>(future:f,builder:(context,s){if(!s.hasData)return const WaLoading();final items=mapList(s.data!['items']??s.data!['memories']);if(items.isEmpty)return const WaEmptyState(icon:Icons.edit_note_rounded,title:'No drafts',message:'Unfinished memories will wait here safely.');return ListView.separated(padding:const EdgeInsets.all(20),itemCount:items.length,separatorBuilder:(_,__)=>const SizedBox(height:10),itemBuilder:(context,i)=>WaCard(onTap:()=>Navigator.pushNamed(context,WaRoutes.memoryComposer,arguments:items[i]),child:ListTile(contentPadding:EdgeInsets.zero,title:Text(text(items[i]['title'],fallback:'Untitled draft')),subtitle:Text(_typeLabel(text(items[i]['type']))),trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='delete'&&await waConfirm(context,title:'Delete draft?',message:'This draft will be permanently deleted.',destructive:true)){await AppScope.read(context).api.deleteMemory(text(items[i]['id']));setState(()=>f=AppScope.read(context).api.memories(query:{'status':'draft'}));}},itemBuilder:(_)=>const[PopupMenuItem(value:'delete',child:Text('Delete'))]))));}))])));}

class MemoryDetailScreen extends StatefulWidget{const MemoryDetailScreen({super.key,this.initial=const{}});final Map<String,dynamic>initial;@override State<MemoryDetailScreen> createState()=>_MemoryDetailScreenState();}class _MemoryDetailScreenState extends State<MemoryDetailScreen>{late Map<String,dynamic>m=widget.initial;bool busy=false;final reply=TextEditingController();@override void dispose(){reply.dispose();super.dispose();}Future<void> reload()async{final id=text(m['id']);if(id.isNotEmpty)m=await AppScope.read(context).api.memory(id);if(mounted)setState((){});}@override Widget build(BuildContext context){final id=text(m['id']);return WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.fromLTRB(20,8,20,32),children:[Row(children:[IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded)),const Spacer(),if(id.isNotEmpty)PopupMenuButton<String>(onSelected:(v)async{if(v=='edit')Navigator.pushNamed(context,WaRoutes.memoryComposer,arguments:m);if(v=='delete'&&await waConfirm(context,title:'Delete this memory?',message:'This cannot be undone.',confirmLabel:'Delete permanently',destructive:true)){await AppScope.read(context).api.deleteMemory(id);if(context.mounted)Navigator.pop(context);}},itemBuilder:(_)=>const[PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))])]),const SizedBox(height:12),WaStatusPill(label:_typeLabel(text(m['type'])),icon:_typeIcon(text(m['type']))),const SizedBox(height:14),Text(text(m['title'],fallback:'Our memory'),style:Theme.of(context).textTheme.headlineLarge),const SizedBox(height:9),Text(_date(text(m['occurredAt']??m['createdAt'])),style:Theme.of(context).textTheme.bodySmall),const SizedBox(height:22),if(text(m['body']).isNotEmpty)Text(text(m['body']),style:Theme.of(context).textTheme.bodyLarge),const SizedBox(height:24),WaCard(child:Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:['❤️','🥹','✨','🫶'].map((e)=>InkWell(onTap:id.isEmpty?null:()async{await AppScope.read(context).api.reactMemory(id,e);if(context.mounted)waSnack(context,'Reaction sent $e');},child:Padding(padding:const EdgeInsets.all(10),child:Text(e,style:const TextStyle(fontSize:24))))).toList())),const SizedBox(height:20),const WaSectionTitle('Replies'),...mapList(m['comments']??m['replies']).map((r)=>ListTile(contentPadding:EdgeInsets.zero,leading:const CircleAvatar(backgroundColor:WaColors.blush,child:Icon(Icons.favorite,size:15,color:WaColors.rose)),title:Text(text(r['authorName']??asMap(r['author'])['displayName'],fallback:'Us')),subtitle:Text(text(r['body'])))),if(id.isNotEmpty)Row(children:[Expanded(child:TextField(controller:reply,decoration:const InputDecoration(hintText:'Write a reply…'))),const SizedBox(width:8),IconButton.filled(onPressed:busy?null:()async{if(reply.text.trim().isEmpty)return;setState(()=>busy=true);try{await AppScope.read(context).api.addMemoryComment(id,reply.text.trim());reply.clear();await reload();}finally{if(mounted)setState(()=>busy=false);}},icon:const Icon(Icons.send_rounded))])])));}}

class LockedCapsuleScreen extends StatelessWidget{const LockedCapsuleScreen({super.key,this.data=const{}});final Map<String,dynamic>data;@override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:Padding(padding:const EdgeInsets.all(24),child:Column(children:[Align(alignment:Alignment.centerLeft,child:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const Spacer(),Container(width:116,height:116,decoration:const BoxDecoration(shape:BoxShape.circle,color:WaColors.blush),child:const Icon(Icons.lock_clock_rounded,size:55,color:WaColors.rose)),const SizedBox(height:22),Text(text(data['title'],fallback:'A time capsule'),style:Theme.of(context).textTheme.headlineMedium,textAlign:TextAlign.center),const SizedBox(height:9),Text('Locked until ${_date(text(data['unlockAt']))}',textAlign:TextAlign.center),const SizedBox(height:20),const WaStatusPill(label:'Still waiting together',icon:Icons.hourglass_bottom_rounded),const Spacer()]))) );}

class CapsuleReadyScreen extends StatelessWidget {
  const CapsuleReadyScreen({super.key, this.data = const {}});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    return WaScaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.mark_email_read_rounded, size: 70, color: WaColors.rose),
              const SizedBox(height: 18),
              Text('Your capsule is ready', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
              const SizedBox(height: 9),
              const Text('A little piece of the past is waiting for both of you.', textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.pushReplacementNamed(context, WaRoutes.capsuleReveal, arguments: data),
                child: const Text('Open together'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CapsuleRevealScreen extends StatelessWidget {
  const CapsuleRevealScreen({super.key, this.data = const {}});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    return WaScaffold(
      body: Center(
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 900),
          tween: Tween(begin: .65, end: 1),
          curve: Curves.elasticOut,
          builder: (context, value, child) => Transform.scale(scale: value, child: child),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: WaCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.favorite_rounded, size: 66, color: WaColors.rose),
                  const SizedBox(height: 18),
                  Text(text(data['title'], fallback: 'For this moment'), style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  Text(text(data['body'], fallback: 'Your time capsule has been revealed.'), textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, WaRoutes.memoryDetail, arguments: data),
                    child: const Text('Keep reading'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MediaViewerScreen extends StatelessWidget{const MediaViewerScreen({super.key,this.url});final String?url;@override Widget build(BuildContext context)=>Scaffold(backgroundColor:Colors.black,appBar:AppBar(backgroundColor:Colors.black,foregroundColor:Colors.white),body:Center(child:url==null?const Icon(Icons.photo_rounded,size:80,color:Colors.white54):InteractiveViewer(child:Image.network(url!,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.broken_image_rounded,size:80,color:Colors.white54)))));}

IconData _typeIcon(String type)=>switch(type){'letter'=>Icons.mail_outline_rounded,'love_note'=>Icons.favorite_border_rounded,'promise'=>Icons.handshake_outlined,'milestone'=>Icons.flag_outlined,'time_capsule'=>Icons.lock_clock_outlined,_=>Icons.photo_camera_back_outlined};
String _typeLabel(String type)=>switch(type){'love_note'=>'Love Note','time_capsule'=>'Time Capsule','letter'=>'Letter','promise'=>'Promise','milestone'=>'Milestone',_=>'Moment'};
String _date(String raw){final d=DateTime.tryParse(raw);if(d==null)return raw.isEmpty?'Saved together':raw;return DateFormat('MMM d, yyyy').format(d.toLocal());}
