import 'package:flutter/material.dart';

import '../../../app/route_names.dart';
import '../../../core/theme/whileaway_theme.dart';
import '../../../core/utils/json_utils.dart';
import '../../../state/app_scope.dart';
import '../../widgets/wa_components.dart';

class UsScreen extends StatelessWidget {
  const UsScreen({super.key});
  @override Widget build(BuildContext context){
    final c=AppScope.of(context), user=c.user, partner=c.partner, space=c.space;
    final me=text(user['displayName'],fallback:'You'), them=text(partner['displayName'],fallback:'Partner');
    return WaScaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.fromLTRB(20,18,20,34),children:[
      Row(children:[Text('Us',style:Theme.of(context).textTheme.headlineLarge),const Spacer(),IconButton(onPressed:()=>Navigator.pushNamed(context,WaRoutes.settingsHub),icon:const Icon(Icons.settings_outlined))]),const SizedBox(height:18),
      WaCard(child:Column(children:[Row(mainAxisAlignment:MainAxisAlignment.center,children:[_Avatar(label:me),Padding(padding:const EdgeInsets.symmetric(horizontal:12),child:Icon(Icons.favorite_rounded,color:WaColors.rose,size:30)),_Avatar(label:them)]),const SizedBox(height:14),Text(text(space['name'],fallback:'Our private space'),style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:4),Text(text(space['tagline'],fallback:'Only the two of you belong here.'),style:Theme.of(context).textTheme.bodySmall,textAlign:TextAlign.center),const SizedBox(height:16),Row(children:[Expanded(child:OutlinedButton(onPressed:()=>Navigator.pushNamed(context,WaRoutes.myProfile),child:const Text('My profile'))),const SizedBox(width:8),Expanded(child:OutlinedButton(onPressed:()=>Navigator.pushNamed(context,WaRoutes.partnerDetail),child:const Text('Partner')))])])),
      const SizedBox(height:18),WaCard(child:Column(children:[WaActionTile(icon:Icons.favorite_outline_rounded,title:'Relationship',subtitle:'Shared details, dates and your story',onTap:()=>Navigator.pushNamed(context,WaRoutes.relationshipDetails)),const Divider(),WaActionTile(icon:Icons.play_circle_outline_rounded,title:'Together',subtitle:'Watch or listen in sync',onTap:()=>Navigator.pushNamed(context,WaRoutes.togetherEntry)),const Divider(),WaActionTile(icon:Icons.notifications_none_rounded,title:'Pings & alerts',onTap:()=>Navigator.pushNamed(context,WaRoutes.notifications))])),
      const SizedBox(height:12),WaCard(child:Column(children:[WaActionTile(icon:Icons.palette_outlined,title:'Appearance',subtitle:'Shared theme and personal backgrounds',onTap:()=>Navigator.pushNamed(context,WaRoutes.appearance)),const Divider(),WaActionTile(icon:Icons.workspace_premium_outlined,title:'Plan & billing',onTap:()=>Navigator.pushNamed(context,WaRoutes.plans)),const Divider(),WaActionTile(icon:Icons.tune_rounded,title:'Settings',onTap:()=>Navigator.pushNamed(context,WaRoutes.settingsHub))])),
      const SizedBox(height:16),Center(child:InkWell(onTap:()=>Navigator.pushNamed(context,WaRoutes.securityHub),child:const WaStatusPill(label:'Private by design',icon:Icons.lock_outline_rounded))),
    ])));
  }
}
class _Avatar extends StatelessWidget{const _Avatar({required this.label});final String label;@override Widget build(BuildContext context)=>Column(children:[CircleAvatar(radius:31,backgroundColor:WaColors.blushStrong,child:Text(label.isEmpty?'?':label[0].toUpperCase(),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:20,color:WaColors.burgundy))),const SizedBox(height:6),SizedBox(width:84,child:Text(label,textAlign:TextAlign.center,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w700))) ]);}
