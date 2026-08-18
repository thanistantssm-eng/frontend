import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../app/route_names.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/whileaway_theme.dart';
import '../../../core/utils/json_utils.dart';
import '../../../state/app_scope.dart';
import '../../widgets/wa_components.dart';
import '../features/ping_notifications.dart';

class PingStandaloneScreen extends StatelessWidget{const PingStandaloneScreen({super.key});@override Widget build(BuildContext context)=>Scaffold(backgroundColor:WaColors.ivory,body:SafeArea(child:Stack(children:[const Align(alignment:Alignment.bottomCenter,child:SendPingSheet()),Positioned(left:8,top:4,child:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close_rounded))) ])));}

class InviteStateScreen extends StatelessWidget{const InviteStateScreen({super.key,required this.kind});final String kind;@override Widget build(BuildContext context){final cfg=switch(kind){'invalid'=>(Icons.link_off_rounded,'Invalid invite','This invite code could not be verified.'),'expired'=>(Icons.timer_off_outlined,'Invite expired','Ask your partner to create a new invite.'),'full'=>(Icons.people_alt_outlined,'Space is full','This private space already has its two members.'),_=>(Icons.favorite_border_rounded,'Invite preview','Review the private space before joining.')};return WaScaffold(body:Center(child:WaEmptyState(icon:cfg.$1,title:cfg.$2,message:cfg.$3,actionLabel:'Back',onAction:()=>Navigator.pop(context))));}}

class SimpleFeatureScreen extends StatelessWidget{
 const SimpleFeatureScreen({super.key,required this.title,required this.icon,required this.message,this.actionLabel,this.onAction}); final String title,message;final IconData icon;final String?actionLabel;final VoidCallback?onAction;
 @override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:title,leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:28),WaEmptyState(icon:icon,title:title,message:message,actionLabel:actionLabel,onAction:onAction)])));
}

class AttachmentSheetScreen extends StatelessWidget{const AttachmentSheetScreen({super.key});@override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:'Share in Chat',leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close_rounded))),const SizedBox(height:16),WaCard(child:Column(children:[WaActionTile(icon:Icons.camera_alt_outlined,title:'Camera',onTap:()=>Navigator.pushNamed(context,WaRoutes.cameraPermission)),WaActionTile(icon:Icons.photo_library_outlined,title:'Photo / Video Library',onTap:()=>Navigator.pushNamed(context,WaRoutes.photoPermission)),WaActionTile(icon:Icons.insert_drive_file_outlined,title:'File',onTap:()=>Navigator.pushNamed(context,WaRoutes.attachmentPreview)),WaActionTile(icon:Icons.auto_stories_outlined,title:'Share a Memory',onTap:()=>Navigator.pushNamed(context,WaRoutes.memories))]))])));}

class VoicePreviewScreen extends StatelessWidget {
  const VoicePreviewScreen({super.key, this.data = const {}});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    return WaScaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: WaCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.graphic_eq_rounded, size: 64, color: WaColors.rose),
                const SizedBox(height: 14),
                Text('Voice preview • ${integer(data['duration'])}s', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Delete'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          waSnack(context, 'Voice upload wiring is ready for the private media pipeline.');
                          Navigator.popUntil(context, (route) => route.isFirst);
                        },
                        child: const Text('Send'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CheckoutScreen extends StatefulWidget{const CheckoutScreen({super.key,this.plan=const{}});final Map<String,dynamic>plan;@override State<CheckoutScreen> createState()=>_CheckoutScreenState();}
class _CheckoutScreenState extends State<CheckoutScreen>{final first=TextEditingController(),last=TextEditingController(),email=TextEditingController(),phone=TextEditingController(),address=TextEditingController(),city=TextEditingController(),country=TextEditingController(text:'Sri Lanka');bool busy=false;String?error;@override void dispose(){for(final c in[first,last,email,phone,address,city,country]){c.dispose();}super.dispose();}Future<void>pay()async{setState(()=>{busy=true,error=null});try{final result=await AppScope.read(context).api.createPayment({'planId':text(widget.plan['id']),'firstName':first.text.trim(),'lastName':last.text.trim(),'email':email.text.trim(),'phone':phone.text.trim(),'address':address.text.trim(),'city':city.text.trim(),'country':country.text.trim()});if(mounted)Navigator.pushReplacementNamed(context,WaRoutes.paymentFailedPending,arguments:result);}on ApiException catch(e){setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}}@override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:'Checkout',subtitle:text(widget.plan['name'],fallback:'Selected plan'),leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:18),Row(children:[Expanded(child:TextField(controller:first,decoration:const InputDecoration(labelText:'First name'))),const SizedBox(width:10),Expanded(child:TextField(controller:last,decoration:const InputDecoration(labelText:'Last name')))]),const SizedBox(height:10),TextField(controller:email,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'Email')),const SizedBox(height:10),TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'Phone')),const SizedBox(height:10),TextField(controller:address,decoration:const InputDecoration(labelText:'Address')),const SizedBox(height:10),Row(children:[Expanded(child:TextField(controller:city,decoration:const InputDecoration(labelText:'City'))),const SizedBox(width:10),Expanded(child:TextField(controller:country,decoration:const InputDecoration(labelText:'Country')))]),if(error!=null)...[const SizedBox(height:12),WaErrorBanner(error:error!)],const SizedBox(height:18),FilledButton(onPressed:busy?null:pay,child:Text(busy?'Preparing payment…':'Continue / Pay')),const SizedBox(height:8),const Text('WhileAway does not require separate email/phone OTP verification for this form. External payment-provider requirements may still apply.',style:TextStyle(fontSize:12,color:WaColors.muted))])));}

class PaymentStateScreen extends StatefulWidget{const PaymentStateScreen({super.key,required this.success,this.data=const{}});final bool success;final Map<String,dynamic>data;@override State<PaymentStateScreen> createState()=>_PaymentStateScreenState();}class _PaymentStateScreenState extends State<PaymentStateScreen>{@override Widget build(BuildContext context){final status=text(widget.data['status'],fallback:widget.success?'success':'pending');final ok=widget.success||['paid','success','completed'].contains(status);return WaScaffold(body:Center(child:WaEmptyState(icon:ok?Icons.check_circle_outline_rounded:Icons.hourglass_top_rounded,title:ok?'Plan active':'Payment $status',message:ok?'Your access has been updated.':'Payment success is never assumed. Refresh the server confirmation or go back to Plans.',actionLabel:ok?'Done':'Back to Plans',onAction:()=>Navigator.pushNamedAndRemoveUntil(context,WaRoutes.plans,(r)=>r.isFirst))));}}

class StorageBreakdownScreen extends StatelessWidget{const StorageBreakdownScreen({super.key});@override Widget build(BuildContext context){final access=AppScope.of(context).access;return WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:'Storage',leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:20),WaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.storage_rounded,color:WaColors.rose,size:38),const SizedBox(height:12),Text('Shared-space storage',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),Text('Used: ${text(access['storageUsed'],fallback:'Available from backend access data')}'),Text('Limit: ${text(access['storageLimit'],fallback:'Based on current plan')}')]))])));}}

class DestructiveFlowScreen extends StatefulWidget{const DestructiveFlowScreen({super.key,required this.kind});final String kind;@override State<DestructiveFlowScreen> createState()=>_DestructiveFlowScreenState();}
class _DestructiveFlowScreenState extends State<DestructiveFlowScreen>{final password=TextEditingController(),confirmation=TextEditingController();bool busy=false;String?error;@override void dispose(){password.dispose();confirmation.dispose();super.dispose();}String get title=>switch(widget.kind){'disconnect'=>'Disconnect / Leave','archive'=>'Archive Space','deleteAccount'=>'Delete Account','deleteSpace'=>'Delete Shared Space',_=>'Account lifecycle'};String get expected=>switch(widget.kind){'disconnect'=>'DISCONNECT','archive'=>'ARCHIVE','deleteAccount'=>'DELETE','deleteSpace'=>'DELETE SPACE',_=>'CONFIRM'};
 Future<void>run()async{if(widget.kind=='deleteSpace'){setState(()=>error='The frozen backend contract has no delete-shared-space endpoint. Use Archive Space or Disconnect / Leave instead.');return;}setState(()=>{busy=true,error=null});try{if(widget.kind=='disconnect')await AppScope.read(context).api.disconnectPartner(password.text,confirmation.text);if(widget.kind=='archive')await AppScope.read(context).api.archiveSpace(password.text,confirmation.text);if(widget.kind=='deleteAccount'){final r=await AppScope.read(context).api.requestDeletion(password.text,confirmation.text);if(mounted){Navigator.pushReplacementNamed(context,WaRoutes.deletionScheduled,arguments:r);return;}}if(mounted){await AppScope.read(context).refreshBootstrap();Navigator.popUntil(context,(r)=>r.isFirst);}}on ApiException catch(e){if(mounted)setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:title,leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:20),WaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.warning_amber_rounded,color:WaColors.danger,size:38),const SizedBox(height:10),Text('Review what happens first',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),const Text('Shared memories, messages, media, partner access and account ownership may be affected. Export your data before a destructive action if needed.'),const SizedBox(height:12),OutlinedButton(onPressed:()=>Navigator.pushNamed(context,WaRoutes.dataExport),child:const Text('Export first'))])),const SizedBox(height:16),TextField(controller:password,obscureText:true,decoration:const InputDecoration(labelText:'Current password')),const SizedBox(height:10),TextField(controller:confirmation,decoration:InputDecoration(labelText:'Type $expected to confirm')),if(error!=null)...[const SizedBox(height:12),WaErrorBanner(error:error!)],const SizedBox(height:18),FilledButton(style:FilledButton.styleFrom(backgroundColor:WaColors.danger),onPressed:busy?null:run,child:Text(busy?'Working…':title))])));}

class DeletionScheduledScreen extends StatelessWidget{const DeletionScheduledScreen({super.key,this.data=const{}});final Map<String,dynamic>data;@override Widget build(BuildContext context)=>WaScaffold(body:Center(child:WaEmptyState(icon:Icons.schedule_rounded,title:'Deletion scheduled',message:'Your deletion request was accepted by the server. You can cancel within the server-defined window when available.',actionLabel:'Return to settings',onAction:()=>Navigator.pushNamedAndRemoveUntil(context,WaRoutes.settingsHub,(r)=>r.isFirst))));}

class HelpAboutScreen extends StatelessWidget{const HelpAboutScreen({super.key,this.section});final String?section;@override Widget build(BuildContext context)=>WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[WaPageHeader(title:section=='privacy'?'Privacy':section=='terms'?'Terms':'Help & About',leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded))),const SizedBox(height:18),WaCard(child:Column(children:[WaActionTile(icon:Icons.favorite_outline_rounded,title:'How WhileAway works',subtitle:'A private shared space for two'),const Divider(),WaActionTile(icon:Icons.privacy_tip_outlined,title:'Privacy',subtitle:'Private media is accessed through backend-authorized temporary URLs'),const Divider(),WaActionTile(icon:Icons.description_outlined,title:'Terms'),const Divider(),WaActionTile(icon:Icons.bug_report_outlined,title:'Report a problem'),const Divider(),WaActionTile(icon:Icons.info_outline_rounded,title:'App version',subtitle:'Frontend 1.0.0 • API /api/v1') ])),const SizedBox(height:14),Text(AppConfig.hasApiBaseUrl?'API build target configured':'API_BASE_URL is not set in this build.',style:Theme.of(context).textTheme.bodySmall,textAlign:TextAlign.center)])));}

class PermissionScreen extends StatefulWidget{const PermissionScreen({super.key,required this.kind});final String kind;@override State<PermissionScreen> createState()=>_PermissionScreenState();}class _PermissionScreenState extends State<PermissionScreen>{String status='Not requested';Permission get permission=>switch(widget.kind){'camera'=>Permission.camera,'microphone'=>Permission.microphone,'photos'=>Permission.photos,'notifications'=>Permission.notification,_=>Permission.notification};IconData get icon=>switch(widget.kind){'camera'=>Icons.camera_alt_outlined,'microphone'=>Icons.mic_none_rounded,'photos'=>Icons.photo_library_outlined,_=>Icons.notifications_none_rounded};Future<void>ask()async{final s=await permission.request();setState(()=>status=s.name);if(s.isPermanentlyDenied)await openAppSettings();}@override Widget build(BuildContext context)=>WaScaffold(body:Center(child:Padding(padding:const EdgeInsets.all(24),child:WaEmptyState(icon:icon,title:'${widget.kind[0].toUpperCase()}${widget.kind.substring(1)} permission',message:'WhileAway asks only when this feature needs access. Current state: $status',actionLabel:'Continue',onAction:ask)))) ;}
