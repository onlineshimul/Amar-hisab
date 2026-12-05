import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:excel/excel.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

const projectUrl = String.fromEnvironment('SUPABASE_URL');
const publishableKey = String.fromEnvironment('SUPABASE_KEY');
final supabase = Supabase.instance.client;
final money = NumberFormat.currency(locale: 'en_US', symbol: '৳');
final ValueNotifier<bool> englishMode = ValueNotifier<bool>(false);
String tr(String bn, String en) => englishMode.value ? en : bn;

Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 if (projectUrl.isEmpty || publishableKey.isEmpty) { runApp(const SetupApp()); return; }
 await Supabase.initialize(url: projectUrl, anonKey: publishableKey);
 final preferences = await SharedPreferences.getInstance();
 englishMode.value = preferences.getBool('englishMode') ?? false;
 runApp(const AmarHisabApp());
}
class SetupApp extends StatelessWidget { const SetupApp({super.key}); @override Widget build(BuildContext c)=>const MaterialApp(home: Scaffold(body: Center(child: Padding(padding: EdgeInsets.all(24),child: Text('App configuration is missing. Build with SUPABASE_URL and SUPABASE_KEY.',textAlign: TextAlign.center))))); }
class AmarHisabApp extends StatelessWidget { const AmarHisabApp({super.key}); @override Widget build(BuildContext c)=>MaterialApp(title:'Amar Hisab',debugShowCheckedModeBanner:false,theme:ThemeData(colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xff16834a)),useMaterial3:true),home: ValueListenableBuilder<bool>(valueListenable: englishMode, builder: (context, english, _) => supabase.auth.currentUser==null?AuthPage():HomePage())); }
const developerFacebookUrl = 'https://www.facebook.com/share/1FTG8WecUP/';

class DeveloperCredit extends StatelessWidget {
 const DeveloperCredit({super.key});
 Future<void> openFacebook() async {
  final uri = Uri.parse(developerFacebookUrl);
  await launchUrl(uri, mode: LaunchMode.externalApplication);
 }
 @override Widget build(BuildContext context) => TextButton.icon(
  onPressed: openFacebook,
  icon: const Icon(Icons.facebook, size: 18),
  label: const Text('Developed by OnlineShimul'),
 );
}

class AboutPage extends StatelessWidget {
 const AboutPage({super.key});
 @override Widget build(BuildContext context) => Scaffold(
  appBar: AppBar(title: Text(tr('অ্যাপ সম্পর্কে','About app'))),
  body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
   mainAxisSize: MainAxisSize.min,
   children: const [
    Icon(Icons.account_balance_wallet, size: 64, color: Color(0xff16834a)),
    SizedBox(height: 12),
    Text('Amar Hisab', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
    SizedBox(height: 8),
    Text('আপনার ব্যক্তিগত আয়-ব্যয়ের হিসাব রাখুন।', textAlign: TextAlign.center),
    SizedBox(height: 20),
    DeveloperCredit(),
   ],
  ))),
 );
}

class SettingsPage extends StatefulWidget { const SettingsPage({super.key}); @override State<SettingsPage> createState()=>_SettingsPageState(); }
class _SettingsPageState extends State<SettingsPage> {
  Future<void> setLanguage(bool value) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('englishMode', value);
    englishMode.value = value;
    if (mounted) setState(() {});
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('সেটিংস','Settings'))),
    body: ListView(children: [
      SwitchListTile(
        value: englishMode.value,
        title: Text(tr('English ভাষা ব্যবহার করুন','Use English language')),
        subtitle: Text(tr('বাংলা / English পরিবর্তন','Switch Bangla / English')),
        onChanged: setLanguage,
      ),
      const Divider(),
      ListTile(leading: const Icon(Icons.info_outline), title: Text(tr('অ্যাপ সম্পর্কে','About app')),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutPage()))),
      const DeveloperCredit(),
    ]),
  );
}

class AuthPage extends StatefulWidget { const AuthPage({super.key}); @override State<AuthPage> createState()=>_AuthPageState(); }
class _AuthPageState extends State<AuthPage>{ final email=TextEditingController(),pass=TextEditingController(),name=TextEditingController(),otp=TextEditingController(); bool signup=false,busy=false,awaitingOtp=false; String error='';
 Future<void> resetPassword() async {if(email.text.trim().isEmpty || !email.text.trim().contains('@')){setState(()=>error='পাসওয়ার্ড রিসেটের জন্য ইমেইল লিখুন।');return;}setState(()=>busy=true);try{await supabase.auth.resetPasswordForEmail(email.text.trim());setState(()=>error='পাসওয়ার্ড রিসেটের নির্দেশনা ইমেইলে পাঠানো হয়েছে।');}catch(e){setState(()=>error='রিসেট করা যায়নি: $e');}finally{if(mounted)setState(()=>busy=false);}}
 Future<void> go() async {setState(()=>busy=true);try{final identity=email.text.trim();final isEmail=identity.contains('@');if(identity.isEmpty||pass.text.length<6||(signup&&name.text.trim().isEmpty)){setState(()=>error='নাম, ইমেইল/ফোন এবং কমপক্ষে ৬ অক্ষরের পাসওয়ার্ড দিন।');return;}if(signup){final result=isEmail?await supabase.auth.signUp(email:identity,password:pass.text,data:{'full_name':name.text.trim()}):await supabase.auth.signUp(phone:identity,password:pass.text,data:{'full_name':name.text.trim()});if(result.session==null){setState((){awaitingOtp=!isEmail;error=isEmail?'অ্যাকাউন্ট তৈরি হয়েছে। ইমেইল যাচাই করে তারপর লগইন করুন।':'SMS-এ পাঠানো OTP লিখে Verify করুন।';});return;}}else{if(isEmail){await supabase.auth.signInWithPassword(email:identity,password:pass.text);}else{await supabase.auth.signInWithPassword(phone:identity,password:pass.text);}}if(mounted)Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const HomePage()));}catch(e){setState(()=>error=e.toString());}finally{if(mounted)setState(()=>busy=false);}}
 Future<void> verifyPhoneOtp() async {
  if (otp.text.trim().isEmpty) { setState(() => error = 'OTP লিখুন।'); return; }
  setState(() => busy = true);
  try {
    await supabase.auth.verifyOTP(phone: email.text.trim(), token: otp.text.trim(), type: OtpType.sms);
    if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
  } catch (e) { setState(() => error = 'OTP যাচাই হয়নি: ' + e.toString()); }
  finally { if (mounted) setState(() => busy = false); }
}
 @override Widget build(BuildContext c)=>Scaffold(body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.account_balance_wallet,size:64,color:Color(0xff16834a)),const Text('Amar Hisab',style:TextStyle(fontSize:28,fontWeight:FontWeight.bold)),if(signup)TextField(controller:name,decoration:const InputDecoration(labelText:'আপনার নাম')),if(awaitingOtp)TextField(controller:otp,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'SMS OTP')),TextField(controller:email,decoration:const InputDecoration(labelText:'Email or Phone')),TextField(controller:pass,obscureText:true,decoration:InputDecoration(labelText:tr('পাসওয়ার্ড','Password'))),if(error.isNotEmpty)Text(error,style:const TextStyle(color:Colors.red)),const SizedBox(height:16),FilledButton(onPressed:busy?null:(awaitingOtp?verifyPhoneOtp:go),child:Text(busy?tr('অপেক্ষা করুন...','Please wait'):awaitingOtp?tr('OTP যাচাই করুন','Verify OTP'):signup?tr('অ্যাকাউন্ট তৈরি করুন','Create account'):tr('লগইন','Login'))),if(!awaitingOtp)TextButton(onPressed:()=>setState(()=>signup=!signup),child:Text(signup?tr('আগে অ্যাকাউন্ট আছে? লগইন','Already have an account? Login'):tr('নতুন অ্যাকাউন্ট খুলুন','Create new account'))),if(!signup)TextButton(onPressed:busy?null:resetPassword,child:Text(tr('পাসওয়ার্ড ভুলে গেছেন?','Forgot password?'))),const SizedBox(height:20),const DeveloperCredit()]))));}
class HomePage extends StatefulWidget {const HomePage({super.key});@override State<HomePage> createState()=>_HomePageState();}
class _HomePageState extends State<HomePage>{List<Map<String,dynamic>> ledgers=[];List<Map<String,dynamic>> entries=[];bool busy=true;bool hasActiveSubscription=false;DateTime? subscriptionEndsAt;String error='';
 Future<void> load()async{try{final now=DateTime.now().toUtc().toIso8601String();final sub=await supabase.from('subscriptions').select('ends_at').eq('user_id',supabase.auth.currentUser!.id).eq('status','active').lte('starts_at',now).gt('ends_at',now).order('ends_at',ascending:false).limit(1).maybeSingle();hasActiveSubscription=sub!=null;if(sub!=null)subscriptionEndsAt=DateTime.tryParse(sub['ends_at'].toString());final r=await supabase.from('ledgers').select().order('created_at',ascending:false);ledgers=List<Map<String,dynamic>>.from(r);final er=await supabase.from('ledger_entries').select().order('entry_date',ascending:false);entries=List<Map<String,dynamic>>.from(er);}catch(e){error=e.toString();}if(mounted)setState(()=>busy=false);}
 @override void initState(){super.initState();load();}
 Future<void> addLedger() async {
  if (!hasActiveSubscription) { if (mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentPage())); return; }
  final t = TextEditingController(), opening = TextEditingController(text: '0'), description = TextEditingController();
  final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
    title: const Text('নতুন খাতা'),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: t, decoration: InputDecoration(labelText: tr('খাতার নাম','Ledger name'))),
      TextField(controller: opening, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: tr('প্রারম্ভিক ব্যালেন্স','Opening balance'))),
      TextField(controller: description, decoration: InputDecoration(labelText: tr('বিবরণ (ঐচ্ছিক)','Description (optional)'))),
    ]),
    actions: [
      TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('বাতিল','Cancel'))),
      FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('সংরক্ষণ','Save'))),
    ],
  ));
  final balance = double.tryParse(opening.text.trim());
  if (ok == true && t.text.trim().isNotEmpty && balance != null) {
    try {
      await supabase.from('ledgers').insert({'user_id': supabase.auth.currentUser!.id, 'title': t.text.trim(), 'opening_balance': balance, 'description': description.text.trim()});
      await load();
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('খাতা তৈরি হয়নি: ' + e.toString()))); }
  }
  t.dispose(); opening.dispose(); description.dispose();
}
 double _sumEntries(String type,{bool today=false,bool month=false}){final now=DateTime.now();return entries.where((e){if(e['entry_type']!=type)return false;final d=DateTime.tryParse(e['entry_date'].toString());if(d==null)return false;if(today)return d.year==now.year&&d.month==now.month&&d.day==now.day;if(month)return d.year==now.year&&d.month==now.month;return true;}).fold<double>(0,(s,e)=>s+(e['amount'] as num).toDouble());}
 Future<void> exportPdf()async{final doc=pw.Document();if(ledgers.isEmpty){doc.addPage(pw.Page(build:(_)=>pw.Center(child:pw.Text('No ledger records'))));}for(final ledger in ledgers){final entries=await supabase.from('ledger_entries').select().eq('ledger_id',ledger['id']).order('entry_date');final opening=(ledger['opening_balance'] as num? ?? 0).toDouble();final net=entries.fold<double>(0,(sum,e)=>sum+(e['entry_type']=='income'?1:-1)*(e['amount'] as num).toDouble());doc.addPage(pw.MultiPage(build:(ctx)=>[pw.Text('Amar Hisab - Detailed Ledger Report',style:pw.TextStyle(fontSize:18)),pw.SizedBox(height:8),pw.Text('Ledger: ${ledger['title']}'),pw.Text('Opening balance: ${money.format(opening)}'),pw.SizedBox(height:10),pw.Table.fromTextArray(headers:['Date','Type','Amount','Note'],data:[for(final e in entries)['${e['entry_date']}','${e['entry_type']}','${e['amount']}','${e['note']??''}']]),pw.SizedBox(height:8),pw.Text('Closing balance: ${money.format(opening+net)}')]));}await Printing.layoutPdf(onLayout:(_)=>doc.save());}
 Future<void> exportCsv() async {
  try {
    String quote(Object? value) => '"' + (value?.toString() ?? '').replaceAll('"', '""') + '"';
    final lines = <String>['Ledger,Opening Balance,Date,Type,Amount,Note'];
    for (final ledger in ledgers) {
      final rows = await supabase.from('ledger_entries').select().eq('ledger_id', ledger['id']).order('entry_date');
      for (final row in rows) {
        lines.add([
          ledger['title'], ledger['opening_balance'] ?? 0, row['entry_date'],
          row['entry_type'], row['amount'], row['note'] ?? ''
        ].map(quote).join(','));
      }
    }
    final dir = await getTemporaryDirectory();
    final file = File(dir.path + '/amar_hisab_report.csv');
    await file.writeAsString('\uFEFF' + lines.join('\r\n'), flush: true);
    await Share.shareXFiles([XFile(file.path)], text: 'Amar Hisab CSV report');
  } catch (e) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('CSV export failed: ' + e.toString())));
  }
}
Future<void> exportExcel()async{final book=Excel.createExcel();final sheet=book['Entries'];sheet.appendRow(['Ledger','Opening Balance','Date','Type','Amount','Note'].map((v)=>TextCellValue(v)).toList());for(final ledger in ledgers){final entries=await supabase.from('ledger_entries').select().eq('ledger_id',ledger['id']).order('entry_date');for(final e in entries){sheet.appendRow([TextCellValue('${ledger['title']}'),DoubleCellValue((ledger['opening_balance'] as num? ?? 0).toDouble()),TextCellValue('${e['entry_date']}'),TextCellValue('${e['entry_type']}'),DoubleCellValue((e['amount'] as num).toDouble()),TextCellValue('${e['note']??''}')]);}}final bytes=book.encode();if(bytes==null)return;final dir=await getTemporaryDirectory();final file=File('${dir.path}/amar_hisab_detailed.xlsx');await file.writeAsBytes(bytes,flush:true);await Share.shareXFiles([XFile(file.path)],text:'Amar Hisab detailed report');}
 Widget _categoryChart() {
  final totals = <String,double>{};
  for (final entry in entries.where((e) => e['entry_type'] == 'expense')) {
    final key = (entry['category'] ?? 'অন্যান্য').toString();
    totals[key] = (totals[key] ?? 0) + (entry['amount'] as num).toDouble();
  }
  if (totals.isEmpty) return const SizedBox.shrink();
  final sorted = totals.entries.toList()..sort((a,b) => b.value.compareTo(a.value));
  final maxValue = sorted.first.value;
  return Card(margin: const EdgeInsets.fromLTRB(12,4,12,12), child: Padding(
    padding: const EdgeInsets.all(14),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(tr('ক্যাটাগরি অনুযায়ী খরচ','Expenses by category'), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 10),
      ...sorted.map((e) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(e.key), Text(money.format(e.value))]),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: maxValue <= 0 ? 0 : e.value / maxValue, minHeight: 8),
        ],
      ))),
    ]),
  ));
 }
 @override
 Widget build(BuildContext c) {
  return Scaffold(
   appBar: AppBar(
    title: const Text('Amar Hisab'),
    actions: [
     IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SettingsPage())),icon:const Icon(Icons.settings),tooltip:'Settings'),
     IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const PaymentPage())),icon:const Icon(Icons.payment)),
     IconButton(onPressed:exportPdf,icon:const Icon(Icons.picture_as_pdf)),
     IconButton(onPressed:exportExcel,icon:const Icon(Icons.table_view)),
     IconButton(onPressed:exportCsv,icon:const Icon(Icons.file_download),tooltip:'CSV'),
     IconButton(onPressed:()async{await supabase.auth.signOut();if(mounted)Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const AuthPage()));},icon:const Icon(Icons.logout)),
    ],
   ),
   floatingActionButton: FloatingActionButton(
    onPressed: hasActiveSubscription ? addLedger : () => Navigator.push(context,MaterialPageRoute(builder:(_)=>const PaymentPage())),
    child: Icon(hasActiveSubscription ? Icons.add : Icons.lock),
   ),
   body: busy
    ? const Center(child:CircularProgressIndicator())
    : error.isNotEmpty
     ? Center(child:Text(error))
     : Column(children:[
        _categoryChart(),
        Padding(padding:const EdgeInsets.all(12),child:Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('সারসংক্ষেপ',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),Text('মোট ব্যালেন্স: '+money.format(ledgers.fold<double>(0,(s,l)=>s+((l['opening_balance'] as num?)??0).toDouble())+entries.fold<double>(0,(s,e)=>s+(e['entry_type']=='income'?1:-1)*(e['amount'] as num).toDouble())),style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),Text('মোট আয়: '+money.format(_sumEntries('income'))+'   মোট খরচ: '+money.format(_sumEntries('expense'))),Text('আজকের আয়: '+money.format(_sumEntries('income',today:true))+'   আজকের খরচ: '+money.format(_sumEntries('expense',today:true))),Text('এই মাসের আয়: '+money.format(_sumEntries('income',month:true))+'   এই মাসের খরচ: '+money.format(_sumEntries('expense',month:true)))])))),
        if (!hasActiveSubscription)
         MaterialBanner(
          content: Text(tr('সাবস্ক্রিপশন সক্রিয় নেই। পুরোনো হিসাব দেখা যাবে; নতুন তথ্য যোগ করতে পেমেন্ট করুন।','Subscription inactive. Existing records are viewable; pay to add new records.')),
          leading: const Icon(Icons.lock_outline),
          actions: [TextButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const PaymentPage())),child:Text(tr('পেমেন্ট','Payment')))],
         ),
        if (subscriptionEndsAt != null)
         Padding(
          padding: const EdgeInsets.all(8),
          child: Text('সাবস্ক্রিপশন মেয়াদ: ${DateFormat('dd-MM-yyyy').format(subscriptionEndsAt!.toLocal())}'),
         ),
        Expanded(
         child: ledgers.isEmpty
          ? const Center(child:Text('আপনার প্রথম হিসাবের খাতা তৈরি করুন'))
          : ListView.builder(
             itemCount: ledgers.length,
             itemBuilder:(c,i)=>Card(child:ListTile(
              leading:const Icon(Icons.menu_book,color:Color(0xff16834a)),
              title:Text('${ledgers[i]['title']}'),
              subtitle:Text('${ledgers[i]['description']??''}'),
              onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>LedgerPage(ledger:ledgers[i]))).then((_)=>load()),
             )),
            ),
        ),
       ]),
  );
 }
}

class PaymentPage extends StatefulWidget { const PaymentPage({super.key}); @override State<PaymentPage> createState()=>_PaymentPageState(); }
class _PaymentPageState extends State<PaymentPage> {
 final sender=TextEditingController(), trx=TextEditingController(); String method='bkash', message=''; bool busy=false;
 Future<void> submit() async {
  if(sender.text.trim().isEmpty || trx.text.trim().isEmpty){setState(()=>message='প্রেরকের নম্বর ও Transaction ID পূরণ করুন।');return;}
  setState(()=>busy=true);
  try {
   await supabase.from('payment_requests').insert({'user_id':supabase.auth.currentUser!.id,'method':method,'amount':30,'sender_number':sender.text.trim(),'transaction_id':trx.text.trim(),'status':'pending'});
   setState(()=>message='পেমেন্ট রিকোয়েস্ট জমা হয়েছে। অ্যাডমিন যাচাই করবেন।');
   sender.clear(); trx.clear();
  } catch(e) { setState(()=>message='রিকোয়েস্ট জমা হয়নি: $e'); }
  finally { if(mounted)setState(()=>busy=false); }
 }
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('সাবস্ক্রিপশন পেমেন্ট')),body:ListView(padding:const EdgeInsets.all(20),children:[
  Text(tr('মাসিক সাবস্ক্রিপশন: ৳৩০','Monthly subscription: ৳30'),style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
  const SizedBox(height:12),DropdownButtonFormField<String>(value:method,decoration:InputDecoration(labelText:tr('পেমেন্ট মাধ্যম','Payment method')),items:const [DropdownMenuItem(value:'bkash',child:Text('bKash')),DropdownMenuItem(value:'nagad',child:Text('Nagad')),DropdownMenuItem(value:'rocket',child:Text('Rocket')),DropdownMenuItem(value:'upay',child:Text('Upay'))],onChanged:(v)=>setState(()=>method=v??'bkash')),
  TextField(controller:sender,keyboardType:TextInputType.phone,decoration:InputDecoration(labelText:tr('যে নম্বর থেকে টাকা পাঠিয়েছেন','Sender phone number'))),
  TextField(controller:trx,decoration:InputDecoration(labelText:tr('Transaction ID','Transaction ID'))),
  const SizedBox(height:16),FilledButton(onPressed:busy?null:submit,child:Text(busy?tr('জমা হচ্ছে...','Submitting...'):tr('পেমেন্ট রিকোয়েস্ট জমা দিন','Submit payment request'))),
  if(message.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Text(message))
 ]));
 }

class LedgerPage extends StatefulWidget{final Map<String,dynamic> ledger;const LedgerPage({super.key,required this.ledger});@override State<LedgerPage> createState()=>_LedgerPageState();}
class _LedgerPageState extends State<LedgerPage> {
  List<Map<String,dynamic>> rows = [];
  bool busy = true, canWrite = false;
  Future<void> load() async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      final sub = await supabase.from('subscriptions').select('id')
        .eq('user_id', supabase.auth.currentUser!.id).eq('status', 'active')
        .lte('starts_at', now)
        .gt('ends_at', now).limit(1).maybeSingle();
      canWrite = sub != null;
      final result = await supabase.from('ledger_entries').select()
        .eq('ledger_id', widget.ledger['id']).order('entry_date', ascending: false);
      rows = List<Map<String,dynamic>>.from(result);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
    if (mounted) setState(() => busy = false);
  }
  @override void initState() { super.initState(); load(); }

  double get balance => ((widget.ledger['opening_balance'] as num?) ?? 0).toDouble()
    + rows.fold<double>(0, (s,x) => s + (x['entry_type'] == 'income' ? 1 : -1) * (x['amount'] as num).toDouble());

  Future<void> editEntry({Map<String,dynamic>? row, required bool income}) async {
    if (!canWrite) {
      if (mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentPage()));
      return;
    }
    final amount = TextEditingController(text: row == null ? '' : row['amount'].toString());
    final note = TextEditingController(text: row == null ? '' : (row['note'] ?? '').toString());
    final categories = ['খাবার','বাসা ভাড়া','যাতায়াত','চিকিৎসা','শিক্ষা','বেতন','ব্যবসা','অন্যান্য'];
    String category = (row?['category'] ?? 'অন্যান্য').toString();
    final result = await showDialog<bool>(context: context, builder: (c) => StatefulBuilder(builder: (c,setDialog) => AlertDialog(
      title: Text(row == null ? (income ? 'আয় যোগ করুন' : 'খরচ যোগ করুন') : 'লেনদেন সম্পাদনা'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: tr('টাকার পরিমাণ','Amount'))),
        DropdownButtonFormField<String>(
          value: category, decoration: InputDecoration(labelText: tr('ক্যাটাগরি','Category')),
          items: categories.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: (v) => setDialog(() => category = v ?? 'অন্যান্য'),
        ),
        TextField(controller: note, decoration: InputDecoration(labelText: tr('বিবরণ','Note'))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('বাতিল')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('সংরক্ষণ')),
      ],
    )));
    final value = double.tryParse(amount.text.trim());
    if (result == true && value != null && value > 0) {
      try {
        final data = {
          'ledger_id': widget.ledger['id'],
          'user_id': supabase.auth.currentUser!.id,
          'entry_type': income ? 'income' : 'expense',
          'amount': value,
          'category': category,
          'note': note.text.trim(),
        };
        if (row == null) {
          await supabase.from('ledger_entries').insert(data);
        } else {
          await supabase.from('ledger_entries').update(data).eq('id', row['id']);
        }
        await load();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('সংরক্ষণ হয়নি: ' + e.toString())));
      }
    } else if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('সঠিক টাকার পরিমাণ দিন।')));
    }
    amount.dispose(); note.dispose();
  }

  Future<void> deleteEntry(Map<String,dynamic> row) async {
    if (!canWrite) return;
    final confirm = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: Text(tr('লেনদেন মুছে ফেলবেন?','Delete transaction?')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('বাতিল')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('মুছে ফেলুন','Delete'))),
      ],
    ));
    if (confirm == true) {
      try {
        await supabase.from('ledger_entries').delete().eq('id', row['id']);
        await load();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: Text(widget.ledger['title'].toString())),
    body: busy ? const Center(child: CircularProgressIndicator()) : Column(children: [
      Padding(padding: const EdgeInsets.all(16), child: Text('Balance: ' + money.format(balance), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        FilledButton.icon(onPressed: canWrite ? () => editEntry(income: true) : null, icon: const Icon(Icons.add), label: const Text('আয়')),
        FilledButton.tonalIcon(onPressed: canWrite ? () => editEntry(income: false) : null, icon: const Icon(Icons.remove), label: const Text('খরচ')),
      ]),
      if (!canWrite) const Padding(padding: EdgeInsets.all(8), child: Text('সাবস্ক্রিপশন শেষ। হিসাব শুধু দেখা যাবে।')),
      Expanded(child: rows.isEmpty
        ? const Center(child: Text('এখনো কোনো লেনদেন নেই।'))
        : ListView.builder(itemCount: rows.length, itemBuilder: (c,i) {
          final row = rows[i];
          final income = row['entry_type'] == 'income';
          return Card(child: ListTile(
            title: Text((row['note']?.toString().isNotEmpty == true) ? row['note'].toString() : (row['category'] ?? row['entry_type']).toString()),
            subtitle: Text(row['entry_date'].toString() + ' • ' + (row['category'] ?? 'অন্যান্য').toString()),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text((income ? '+' : '-') + money.format((row['amount'] as num).toDouble()), style: TextStyle(color: income ? Colors.green : Colors.red)),
              if (canWrite) PopupMenuButton<String>(
                onSelected: (v) { if (v == 'edit') editEntry(row: row, income: income); if (v == 'delete') deleteEntry(row); },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('সম্পাদনা')),
                  PopupMenuItem(value: 'delete', child: Text('মুছে ফেলুন')),
                ],
              ),
            ]),
          ));
        }),
      ),
    ]),
  );
}
