import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/route_names.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/whileaway_theme.dart';
import '../../../core/utils/json_utils.dart';
import '../../../state/app_scope.dart';
import '../../widgets/wa_components.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => const WaScaffold(
        body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          WaLogo(size: 42), SizedBox(height: 22), WaLoading(label: 'Opening your private space…')
        ])),
      );
}

class OfflineStartupScreen extends StatefulWidget {
  const OfflineStartupScreen({super.key});
  @override
  State<OfflineStartupScreen> createState() => _OfflineStartupScreenState();
}

class _OfflineStartupScreenState extends State<OfflineStartupScreen> {
  bool checkingCache = false;
  String? cacheMessage;

  @override
  Widget build(BuildContext context) {
    return WaScaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 72, color: WaColors.rose),
              const SizedBox(height: 18),
              Text('You’re offline', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text(
                'Your session stays safe. Reconnect and retry, or continue with the last encrypted safe snapshot when one is available.',
                textAlign: TextAlign.center,
              ),
              if (cacheMessage != null) ...[
                const SizedBox(height: 10),
                Text(cacheMessage!, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => AppScope.read(context).initialize(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry connection'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: checkingCache
                    ? null
                    : () async {
                        setState(() => checkingCache = true);
                        final ok = await AppScope.read(context).continueWithCachedData();
                        if (!ok && mounted) {
                          setState(() {
                            checkingCache = false;
                            cacheMessage = 'No safe cached snapshot is available on this device yet.';
                          });
                        }
                      },
                icon: const Icon(Icons.offline_bolt_outlined),
                label: Text(checkingCache ? 'Checking…' : 'Continue with cached data'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return WaScaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 34, 24, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Align(alignment: Alignment.centerLeft, child: WaLogo(size: 30)),
          const SizedBox(height: 66),
          Container(
            width: 118,
            height: 118,
            alignment: Alignment.center,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: WaColors.blush),
            child: const Icon(Icons.favorite_rounded, size: 58, color: WaColors.rose),
          ),
          const SizedBox(height: 30),
          Text('A private little world for two.', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 12),
          const Text('Save your moments, stay close, talk, ping, call and enjoy time together — in one calm shared space.'),
          const SizedBox(height: 34),
          FilledButton(onPressed: () => Navigator.pushNamed(context, WaRoutes.signIn), child: const Text('Sign in')),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: () => Navigator.pushNamed(context, WaRoutes.createAccount), child: const Text('Create our space')),
          const SizedBox(height: 8),
          TextButton(onPressed: () => Navigator.pushNamed(context, WaRoutes.joinInvite), child: const Text('Join my partner')),
          const SizedBox(height: 28),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            TextButton(onPressed: () => Navigator.pushNamed(context, WaRoutes.helpAbout, arguments: 'privacy'), child: const Text('Privacy')),
            const Text('•'),
            TextButton(onPressed: () => Navigator.pushNamed(context, WaRoutes.helpAbout, arguments: 'terms'), child: const Text('Terms')),
          ]),
        ]),
      ),
    );
  }
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}
class _SignInScreenState extends State<SignInScreen> {
  final username = TextEditingController();
  final password = TextEditingController();
  bool hide = true, busy = false;
  String? error;
  @override void dispose(){username.dispose();password.dispose();super.dispose();}
  Future<void> submit() async {
    if (username.text.trim().isEmpty || password.text.isEmpty) { setState(()=>error='Enter your username and password.'); return; }
    setState(()=>{busy=true,error=null});
    try { await AppScope.read(context).login(username.text, password.text); if(mounted) Navigator.of(context).popUntil((r)=>r.isFirst); }
    on ApiException catch(e){ if(mounted)setState(()=>error=e.message); }
    finally{ if(mounted)setState(()=>busy=false); }
  }
  @override Widget build(BuildContext context)=>WaScaffold(body:ListView(padding:const EdgeInsets.all(24),children:[
    const SizedBox(height:10), Row(children:[IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded)),const Spacer(),const WaLogo(size:23)]),
    const SizedBox(height:36), Text('Welcome back',style:Theme.of(context).textTheme.headlineLarge),const SizedBox(height:8),const Text('Sign in to your private space.'),const SizedBox(height:28),
    TextField(controller:username,textInputAction:TextInputAction.next,autocorrect:false,decoration:const InputDecoration(labelText:'Username',prefixIcon:Icon(Icons.person_outline_rounded))),const SizedBox(height:14),
    TextField(controller:password,obscureText:hide,onSubmitted:(_)=>submit(),decoration:InputDecoration(labelText:'Password',prefixIcon:const Icon(Icons.lock_outline_rounded),suffixIcon:IconButton(onPressed:()=>setState(()=>hide=!hide),icon:Icon(hide?Icons.visibility_outlined:Icons.visibility_off_outlined)))),
    if(error!=null)...[const SizedBox(height:14),WaErrorBanner(error:error!)],const SizedBox(height:20),
    FilledButton(onPressed:busy?null:submit,child:Text(busy?'Signing in…':'Sign in')),const SizedBox(height:10),
    TextButton(onPressed:()=>Navigator.pushNamed(context,WaRoutes.recoveryReset),child:const Text('Forgot password?')),
    const Divider(height:34), OutlinedButton(onPressed:()=>Navigator.pushReplacementNamed(context,WaRoutes.createAccount),child:const Text('Create account')),
    TextButton(onPressed:()=>Navigator.pushReplacementNamed(context,WaRoutes.joinInvite),child:const Text('Join invite')),
  ]));
}

class CreateAccountScreen extends StatefulWidget { const CreateAccountScreen({super.key}); @override State<CreateAccountScreen> createState()=>_CreateAccountScreenState(); }
class _CreateAccountScreenState extends State<CreateAccountScreen>{
  final display=TextEditingController(), username=TextEditingController(), password=TextEditingController(); bool terms=false,hide=true,busy=false;String? error;
  @override void dispose(){display.dispose();username.dispose();password.dispose();super.dispose();}
  Future<void> submit()async{
    if(display.text.trim().length<2||username.text.trim().length<3||password.text.length<10||!terms){setState(()=>error='Complete every field, use a 10+ character strong password, and accept the terms.');return;}
    setState(()=>{busy=true,error=null}); try{await AppScope.read(context).register(username:username.text,displayName:display.text,password:password.text,acceptTerms:terms,timezone:DateTime.now().timeZoneName); if(mounted)Navigator.pushReplacementNamed(context,WaRoutes.recoveryCode);}on ApiException catch(e){if(mounted)setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>WaScaffold(body:ListView(padding:const EdgeInsets.all(24),children:[
    Row(children:[IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded)),const Spacer(),const WaLogo(size:22)]),const SizedBox(height:20),Text('Create your space',style:Theme.of(context).textTheme.headlineLarge),const SizedBox(height:8),const Text('Start with your personal account. Your partner can join with a private invite later.'),const SizedBox(height:24),
    TextField(controller:display,decoration:const InputDecoration(labelText:'Display name')),const SizedBox(height:12),TextField(controller:username,autocorrect:false,decoration:const InputDecoration(labelText:'Username',helperText:'3–30 lowercase letters, numbers or supported symbols')),const SizedBox(height:12),
    TextField(controller:password,obscureText:hide,decoration:InputDecoration(labelText:'Password',helperText:'10+ characters with mixed case and numbers',suffixIcon:IconButton(onPressed:()=>setState(()=>hide=!hide),icon:Icon(hide?Icons.visibility_outlined:Icons.visibility_off_outlined)))),const SizedBox(height:12),
    CheckboxListTile(contentPadding:EdgeInsets.zero,value:terms,onChanged:(v)=>setState(()=>terms=v??false),title:const Text('I accept the Terms & Privacy Policy'),controlAffinity:ListTileControlAffinity.leading),
    if(error!=null)WaErrorBanner(error:error!),const SizedBox(height:16),FilledButton(onPressed:busy?null:submit,child:Text(busy?'Creating…':'Continue')),
  ]));
}

class RecoveryCodeScreen extends StatelessWidget {
  const RecoveryCodeScreen({super.key, this.isReset=false}); final bool isReset;
  @override Widget build(BuildContext context){final c=AppScope.of(context);final code=c.recoveryCodeToShow??'Recovery code unavailable';return PopScope(canPop:false,child:WaScaffold(body:Padding(padding:const EdgeInsets.all(24),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const SizedBox(height:24),const WaLogo(size:25),const SizedBox(height:42),Icon(Icons.key_rounded,size:52,color:WaColors.burgundy),const SizedBox(height:18),Text('Save your recovery code',style:Theme.of(context).textTheme.headlineMedium,textAlign:TextAlign.center),const SizedBox(height:10),const Text('This is sensitive. Keep it somewhere safe. You may need it to reset your password.',textAlign:TextAlign.center),const SizedBox(height:24),
    WaCard(child:SelectableText(code,textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:18,letterSpacing:1.4))),const SizedBox(height:12),OutlinedButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:code)).then((_){if(context.mounted)waSnack(context,'Recovery code copied');}),icon:const Icon(Icons.copy_rounded),label:const Text('Copy code')),const Spacer(),
    FilledButton(onPressed:(){ if(isReset){Navigator.pushNamedAndRemoveUntil(context,WaRoutes.signIn,(r)=>r.isFirst);}else{Navigator.pushReplacementNamed(context,WaRoutes.firstTimeSpaceSetup);}},child:const Text('I saved it')),
  ]))));}
}

class FirstTimeSpaceSetupScreen extends StatefulWidget{const FirstTimeSpaceSetupScreen({super.key});@override State<FirstTimeSpaceSetupScreen> createState()=>_FirstTimeSpaceSetupScreenState();}
class _FirstTimeSpaceSetupScreenState extends State<FirstTimeSpaceSetupScreen>{final name=TextEditingController(),label=TextEditingController(text:'Our anniversary');DateTime? started;bool busy=false;String? error;@override void dispose(){name.dispose();label.dispose();super.dispose();}
 Future<void> save()async{setState(()=>{busy=true,error=null});try{await AppScope.read(context).api.updateSpace({'name':name.text.trim(),'relationshipLabel':label.text.trim(),'timezone':DateTime.now().timeZoneName,if(started!=null)'relationshipStartedAt':started!.toIso8601String()});await AppScope.read(context).refreshBootstrap();if(mounted)Navigator.pushReplacementNamed(context,WaRoutes.invitePartner);}on ApiException catch(e){if(mounted)setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext context)=>WaScaffold(body:ListView(padding:const EdgeInsets.all(24),children:[const WaLogo(size:24),const SizedBox(height:36),Text('Make it yours',style:Theme.of(context).textTheme.headlineLarge),const SizedBox(height:8),const Text('A few shared details make Home feel personal. You can edit these later.'),const SizedBox(height:24),TextField(controller:name,decoration:const InputDecoration(labelText:'Space name',hintText:'Us, Always')),const SizedBox(height:12),TextField(controller:label,decoration:const InputDecoration(labelText:'Special-day label')),const SizedBox(height:12),OutlinedButton.icon(onPressed:()async{final d=await showDatePicker(context:context,firstDate:DateTime(1970),lastDate:DateTime.now(),initialDate:started??DateTime.now());if(d!=null)setState(()=>started=d);},icon:const Icon(Icons.calendar_month_rounded),label:Text(started==null?'Relationship start date':MaterialLocalizations.of(context).formatMediumDate(started!))),if(error!=null)...[const SizedBox(height:12),WaErrorBanner(error:error!)],const SizedBox(height:24),FilledButton(onPressed:busy?null:save,child:Text(busy?'Saving…':'Save & continue')),TextButton(onPressed:()=>Navigator.of(context).popUntil((r)=>r.isFirst),child:const Text('Skip for now'))]));}

class InvitePartnerScreen extends StatefulWidget{const InvitePartnerScreen({super.key});@override State<InvitePartnerScreen> createState()=>_InvitePartnerScreenState();}
class _InvitePartnerScreenState extends State<InvitePartnerScreen>{Map<String,dynamic>? invite;bool busy=false;String? error;Future<void> create()async{setState(()=>{busy=true,error=null});try{invite=await AppScope.read(context).api.createInvite();setState((){});}on ApiException catch(e){setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext context){final code=text(invite?['code']??invite?['inviteCode']);final link=text(invite?['url']??invite?['link']);return WaScaffold(body:ListView(padding:const EdgeInsets.all(24),children:[const WaLogo(size:24),const SizedBox(height:36),Text('Invite your partner',style:Theme.of(context).textTheme.headlineLarge),const SizedBox(height:8),const Text('Generate a private invite. The backend controls its expiry and whether your space can accept a partner.'),const SizedBox(height:24),if(invite==null)WaCard(child:Column(children:[const Icon(Icons.favorite_border_rounded,size:44,color:WaColors.rose),const SizedBox(height:12),const Text('Ready when you are.'),const SizedBox(height:16),FilledButton(onPressed:busy?null:create,child:Text(busy?'Creating…':'Create invite'))]))else WaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const Text('Private invite code',textAlign:TextAlign.center),const SizedBox(height:8),SelectableText(code,textAlign:TextAlign.center,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w800,letterSpacing:2)),const SizedBox(height:14),OutlinedButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:code)),icon:const Icon(Icons.copy_rounded),label:const Text('Copy code')),if(link.isNotEmpty)OutlinedButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:link)),icon:const Icon(Icons.link_rounded),label:const Text('Copy link')),TextButton(onPressed:create,child:const Text('Regenerate'))])),if(error!=null)...[const SizedBox(height:12),WaErrorBanner(error:error!)],const SizedBox(height:24),TextButton(onPressed:()=>Navigator.of(context).popUntil((r)=>r.isFirst),child:const Text('Do this later'))]));}}

class JoinInviteScreen extends StatefulWidget{const JoinInviteScreen({super.key});@override State<JoinInviteScreen> createState()=>_JoinInviteScreenState();}
class _JoinInviteScreenState extends State<JoinInviteScreen>{final code=TextEditingController(),display=TextEditingController(),username=TextEditingController(),password=TextEditingController();Map<String,dynamic>? preview;bool terms=false,busy=false,hide=true;String? error;
 @override void dispose(){code.dispose();display.dispose();username.dispose();password.dispose();super.dispose();}
 Future<void> lookup()async{if(code.text.trim().isEmpty)return;setState(()=>{busy=true,error=null});try{preview=await AppScope.read(context).api.invitePreview(code.text.trim());setState((){});}on ApiException catch(e){setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}}
 Future<void> join()async{setState(()=>{busy=true,error=null});try{await AppScope.read(context).joinWithInvite(inviteCode:code.text,username:username.text,displayName:display.text,password:password.text,acceptTerms:terms,timezone:DateTime.now().timeZoneName);if(mounted)Navigator.pushReplacementNamed(context,WaRoutes.recoveryCode);}on ApiException catch(e){setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext context)=>WaScaffold(body:ListView(padding:const EdgeInsets.all(24),children:[Row(children:[IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded)),const Spacer(),const WaLogo(size:22)]),const SizedBox(height:20),Text('Join your partner',style:Theme.of(context).textTheme.headlineLarge),const SizedBox(height:8),const Text('Paste the private invite code to preview the shared space before creating your account.'),const SizedBox(height:22),TextField(controller:code,textCapitalization:TextCapitalization.characters,onChanged:(_){preview=null;},onSubmitted:(_)=>lookup(),decoration:InputDecoration(labelText:'Invite code',suffixIcon:IconButton(onPressed:lookup,icon:const Icon(Icons.arrow_forward_rounded)))),if(busy)const Padding(padding:EdgeInsets.all(12),child:LinearProgressIndicator()),if(error!=null)...[const SizedBox(height:12),WaErrorBanner(error:error!)],if(preview!=null)...[const SizedBox(height:16),WaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const WaStatusPill(label:'Valid invite',icon:Icons.verified_rounded),const SizedBox(height:12),Text(text(preview!['spaceName']??asMap(preview!['space'])['name'],fallback:'Private space'),style:Theme.of(context).textTheme.titleLarge),Text('Invited by ${text(preview!['inviterName']??asMap(preview!['inviter'])['displayName'],fallback:'your partner')}'),if(text(preview!['expiresAt']).isNotEmpty)Text('Expires: ${text(preview!['expiresAt'])}',style:Theme.of(context).textTheme.bodySmall)])),const SizedBox(height:18),TextField(controller:display,decoration:const InputDecoration(labelText:'Display name')),const SizedBox(height:12),TextField(controller:username,decoration:const InputDecoration(labelText:'Username')),const SizedBox(height:12),TextField(controller:password,obscureText:hide,decoration:InputDecoration(labelText:'Password',suffixIcon:IconButton(onPressed:()=>setState(()=>hide=!hide),icon:Icon(hide?Icons.visibility_outlined:Icons.visibility_off_outlined)))),CheckboxListTile(contentPadding:EdgeInsets.zero,value:terms,onChanged:(v)=>setState(()=>terms=v??false),title:const Text('I accept the Terms & Privacy Policy'),controlAffinity:ListTileControlAffinity.leading),FilledButton(onPressed:busy?null:join,child:const Text('Join private space'))]]));}

class RecoveryResetScreen extends StatefulWidget{const RecoveryResetScreen({super.key});@override State<RecoveryResetScreen> createState()=>_RecoveryResetScreenState();}
class _RecoveryResetScreenState extends State<RecoveryResetScreen>{final username=TextEditingController(),code=TextEditingController(),password=TextEditingController();bool hide=true,busy=false;String? error;@override void dispose(){username.dispose();code.dispose();password.dispose();super.dispose();}Future<void> submit()async{setState(()=>{busy=true,error=null});try{await AppScope.read(context).resetPassword(username:username.text,recoveryCode:code.text,newPassword:password.text);if(mounted)Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const RecoveryCodeScreen(isReset:true)));}on ApiException catch(e){setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext context)=>WaScaffold(body:ListView(padding:const EdgeInsets.all(24),children:[Row(children:[IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back_rounded)),const Spacer(),const WaLogo(size:22)]),const SizedBox(height:26),Text('Recover your account',style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:20),TextField(controller:username,decoration:const InputDecoration(labelText:'Username')),const SizedBox(height:12),TextField(controller:code,decoration:const InputDecoration(labelText:'Recovery code')),const SizedBox(height:12),TextField(controller:password,obscureText:hide,decoration:InputDecoration(labelText:'New password',suffixIcon:IconButton(onPressed:()=>setState(()=>hide=!hide),icon:Icon(hide?Icons.visibility_outlined:Icons.visibility_off_outlined)))),if(error!=null)...[const SizedBox(height:12),WaErrorBanner(error:error!)],const SizedBox(height:18),FilledButton(onPressed:busy?null:submit,child:Text(busy?'Resetting…':'Reset password'))]));}

class AppUnlockScreen extends StatefulWidget{const AppUnlockScreen({super.key});@override State<AppUnlockScreen> createState()=>_AppUnlockScreenState();}
class _AppUnlockScreenState extends State<AppUnlockScreen>{final pin=TextEditingController();String? error;@override void dispose(){pin.dispose();super.dispose();}@override Widget build(BuildContext context)=>WaScaffold(body:Padding(padding:const EdgeInsets.all(24),child:Column(children:[const Spacer(),const Icon(Icons.favorite_rounded,size:62,color:WaColors.rose),const SizedBox(height:14),Text('Your space is locked',style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:8),const Text('Use biometrics or your WhileAway app PIN.',textAlign:TextAlign.center),const SizedBox(height:24),TextField(controller:pin,keyboardType:TextInputType.number,obscureText:true,textAlign:TextAlign.center,maxLength:8,decoration:const InputDecoration(labelText:'App PIN')),if(error!=null)Text(error!,style:const TextStyle(color:WaColors.danger)),const SizedBox(height:10),FilledButton.icon(onPressed:()async{final ok=await AppScope.read(context).unlockWithBiometric();if(!ok&&mounted)setState(()=>error='Biometric unlock was unavailable or cancelled.');},icon:const Icon(Icons.fingerprint_rounded),label:const Text('Unlock with biometrics')),const SizedBox(height:10),OutlinedButton(onPressed:()async{final ok=await AppScope.read(context).unlockWithPin(pin.text);if(!ok&&mounted)setState(()=>error='Incorrect PIN.');},child:const Text('Use PIN')),TextButton(onPressed:()=>AppScope.read(context).signOut(),child:const Text('Sign out')),const Spacer()]))) ;}
