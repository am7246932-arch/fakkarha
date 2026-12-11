import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const FakkarhaApp());

const navy = Color(0xFF17132F);
const purple = Color(0xFF7655E8);
const gold = Color(0xFFFFC857);

class FakkarhaApp extends StatelessWidget {
  const FakkarhaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'فكّرها',
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: Brightness.dark),
      scaffoldBackgroundColor: navy,
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: Colors.white.withValues(alpha: .08),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: gold)),
      ),
    ),
    home: const GamePage(),
  );
}

class Level {
  final int id;
  final String category, emoji, answer, hint;
  Level.fromJson(Map<String,dynamic> j)
      : id=j['id'], category=j['category'], emoji=j['emoji'], answer=j['answer'], hint=j['hint'];
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  List<Level> levels = [];
  int current = 0, coins = 50, score = 0;
  bool loading = true, solved = false, showHint = false;
  String message = '';
  final controller = TextEditingController();
  final focus = FocusNode();

  Level get level => levels[current];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/levels.json');
    final parsed = (jsonDecode(raw) as List).map((e)=>Level.fromJson(e)).toList();
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      levels = parsed;
      current = (prefs.getInt('level') ?? 0).clamp(0, parsed.length-1).toInt();
      coins = prefs.getInt('coins') ?? 50;
      score = prefs.getInt('score') ?? 0;
      loading = false;
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('level', current);
    await p.setInt('coins', coins);
    await p.setInt('score', score);
  }

  String _normalize(String s) {
    const marks = ['َ','ً','ُ','ٌ','ِ','ٍ','ْ','ّ','ـ'];
    for (final m in marks) { s = s.replaceAll(m, ''); }
    s = s.replaceAll(RegExp('[أإآ]'), 'ا').replaceAll('ى','ي').replaceAll('ة','ه');
    return s.toLowerCase().replaceAll(RegExp(r'[\s\p{P}\p{S}]', unicode:true), '');
  }

  void _check() {
    if (solved) return;
    if (_normalize(controller.text) == _normalize(level.answer)) {
      setState(() { solved = true; coins += 10; score += 100; message = 'إجابة صحيحة! أحسنت 🎉'; });
      _save();
    } else {
      setState(() => message = 'مش هي دي الإجابة، جرّب مرة تانية!');
    }
  }

  void _hint() {
    if (solved || showHint) return;
    if (coins < 10) { setState(()=>message='تحتاج 10 عملات لعرض التلميح.'); return; }
    setState(() { coins -= 10; showHint = true; message = 'استخدم التلميح وفكّر كويس!'; });
    _save();
  }

  void _skip() {
    if (solved) { _next(); return; }
    if (coins < 30) { setState(()=>message='تحتاج 30 عملة لتخطي المرحلة.'); return; }
    setState(() { coins -= 30; });
    _next();
  }

  void _next() {
    if (current >= levels.length-1) {
      setState(() { message = 'مبروك! أنهيت كل المراحل 🏆'; solved = true; });
      _save(); return;
    }
    setState(() {
      current++;
      solved = false; showHint = false; message = '';
      controller.clear();
    });
    _save();
  }

  void _restart() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('level'); await p.remove('coins'); await p.remove('score');
    setState(() { current=0; coins=50; score=0; solved=false; showHint=false; message=''; controller.clear(); });
  }

  @override
  void dispose() { controller.dispose(); focus.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child:CircularProgressIndicator(color:gold)));
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('فكّرها', style: TextStyle(fontWeight:FontWeight.w900, fontSize:25)),
        centerTitle: true,
        actions: [IconButton(tooltip:'إعادة اللعبة', onPressed:_restart, icon:const Icon(Icons.restart_alt))],
      ),
      body: SafeArea(child: Directionality(textDirection:TextDirection.rtl, child: ListView(
        padding: const EdgeInsets.fromLTRB(18,8,18,24),
        children: [
          Row(children:[
            _stat(Icons.monetization_on, '$coins', 'عملات', gold),
            const SizedBox(width:10),
            _stat(Icons.stars_rounded, '$score', 'نقاط', const Color(0xFF69D6B5)),
            const SizedBox(width:10),
            _stat(Icons.flag_rounded, '${current+1}/${levels.length}', 'مرحلة', const Color(0xFF9F8BFF)),
          ]),
          const SizedBox(height:22),
          ClipRRect(borderRadius:BorderRadius.circular(20), child: LinearProgressIndicator(
            value:(current+1)/levels.length, minHeight:8, backgroundColor:Colors.white12, color:gold)),
          const SizedBox(height:22),
          Container(
            padding:const EdgeInsets.symmetric(horizontal:16,vertical:9),
            decoration:BoxDecoration(color:purple.withValues(alpha:.22),borderRadius:BorderRadius.circular(30)),
            child:Text('التصنيف: ${level.category}',textAlign:TextAlign.center,style:const TextStyle(color:gold,fontWeight:FontWeight.bold)),
          ),
          const SizedBox(height:18),
          Container(
            padding:const EdgeInsets.symmetric(vertical:30,horizontal:12),
            decoration:BoxDecoration(
              gradient:const LinearGradient(colors:[Color(0xFF30265B),Color(0xFF211B43)],begin:Alignment.topLeft,end:Alignment.bottomRight),
              borderRadius:BorderRadius.circular(28), border:Border.all(color:Colors.white.withValues(alpha:.09))),
            child:Column(children:[
              const Text('خمن الكلمة من الإيموجي',style:TextStyle(color:Colors.white70,fontSize:16)),
              const SizedBox(height:25),
              Text(level.emoji,textAlign:TextAlign.center,style:const TextStyle(fontSize:54)),
              const SizedBox(height:22),
              Text('المرحلة ${current+1}',style:const TextStyle(color:gold,fontWeight:FontWeight.bold)),
            ]),
          ),
          const SizedBox(height:20),
          TextField(
            controller:controller, focusNode:focus, textAlign:TextAlign.center,
            enabled:!solved, textInputAction:TextInputAction.done,
            onSubmitted:(_)=>_check(),
            decoration:const InputDecoration(hintText:'اكتب إجابتك هنا...',hintStyle:TextStyle(color:Colors.white54)),
          ),
          if (showHint) ...[
            const SizedBox(height:10),
            Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:gold.withValues(alpha:.12),borderRadius:BorderRadius.circular(14)),
              child:Text('💡 ${level.hint}',textAlign:TextAlign.center,style:const TextStyle(color:gold))),
          ],
          if (message.isNotEmpty) ...[
            const SizedBox(height:14),
            Text(message,textAlign:TextAlign.center,style:TextStyle(
              color: solved ? const Color(0xFF69D6B5) : Colors.white70,fontWeight:FontWeight.bold)),
          ],
          const SizedBox(height:18),
          if (!solved)
            Row(children:[
              Expanded(child:ElevatedButton.icon(onPressed:_check,icon:const Icon(Icons.check_circle_outline),label:const Text('تحقق'),style:_primary())),
              const SizedBox(width:10),
              Expanded(child:OutlinedButton.icon(onPressed:_hint,icon:const Icon(Icons.lightbulb_outline),label:const Text('تلميح 10'),style:OutlinedButton.styleFrom(foregroundColor:gold,side:const BorderSide(color:gold),padding:const EdgeInsets.symmetric(vertical:15)))),
            ])
          else
            ElevatedButton.icon(onPressed:_next,icon:const Icon(Icons.arrow_back),label:Text(current==levels.length-1?'إنهاء اللعبة':'المرحلة التالية'),style:_primary()),
          const SizedBox(height:10),
          if (!solved) TextButton.icon(onPressed:_skip,icon:const Icon(Icons.skip_next),label:const Text('تخطي المرحلة (30 عملة)'),style:TextButton.styleFrom(foregroundColor:Colors.white70)),
          const SizedBox(height:12),
          const Text('كل إجابة صحيحة تمنحك 100 نقطة و10 عملات',textAlign:TextAlign.center,style:TextStyle(color:Colors.white38,fontSize:12)),
        ],
      ))),
    );
  }

  Widget _stat(IconData icon,String value,String label,Color color)=>Expanded(child:Container(
    padding:const EdgeInsets.symmetric(vertical:12),
    decoration:BoxDecoration(color:Colors.white.withValues(alpha:.06),borderRadius:BorderRadius.circular(16)),
    child:Column(children:[Icon(icon,color:color),const SizedBox(height:4),Text(value,style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Text(label,style:const TextStyle(color:Colors.white54,fontSize:11))]),
  ));

  ButtonStyle _primary()=>ElevatedButton.styleFrom(
    backgroundColor:purple,foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(vertical:15),
    shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)));
}
