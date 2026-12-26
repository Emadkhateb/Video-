import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:share_plus/share_plus.dart';

void main() => runApp(const EditFastApp());

class EditFastApp extends StatelessWidget {
  const EditFastApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EditFast',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF0A0C12), primaryColor: const Color(0xFF3B82F6), cardColor: const Color(0xFF141824)),
      home: const Directionality(textDirection: TextDirection.rtl, child: MainScreen()),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String? _path, _name;
  bool _busy = false;
  final _picker = ImagePicker();
  final _ctrl = TextEditingController();
  final _chips = ['قص السكتات', 'فلاش', 'ألوان سينمائية', 'تسريع 1.5x', 'ريلز 9:16', 'كروما'];
  final _tools = [
    {'id': 'silence', 't': 'قص السكتات', 'i': Icons.content_cut_rounded, 'c': 0xFF3B82F6},
    {'id': 'flash', 't': 'فلاش', 'i': Icons.flash_on_rounded, 'c': 0xFFF59E0B},
    {'id': 'cinema', 't': 'لوكات سينمائية', 'i': Icons.movie_filter_rounded, 'c': 0xFF8B5CF6},
    {'id': 'chroma', 't': 'إزالة الكروما', 'i': Icons.layers_clear_rounded, 'c': 0xFF10B981},
    {'id': 'speed', 't': 'سبيد رامب', 'i': Icons.speed_rounded, 'c': 0xFFEC4899},
    {'id': 'reels', 't': 'ريلز من فيديو', 'i': Icons.crop_portrait_rounded, 'c': 0xFF06B6D4},
    {'id': 'retouch', 't': 'ريتاتش الوش', 'i': Icons.face_retouching_natural, 'c': 0xFFF43F5E},
    {'id': 'split', 't': 'تقسيم الشاشة', 'i': Icons.view_column_rounded, 'c': 0xFF6366F1},
  ];

  Future<void> _pick() async {
    final v = await _picker.pickVideo(source: ImageSource.gallery);
    if (v != null) { setState(() { _path = v.path; _name = v.name; }); _msg('تم تحميل الفيديو! اختر أداة الآن'); }
  }

  Future<void> _exec(String id, {String? p}) async {
    if (_path == null) { await _pick(); if (_path == null) return; }
    String target = id;
    if (p != null && p.isNotEmpty) {
      if (p.contains('سكتات') || p.contains('صمت') || p.contains('قص')) target = 'silence';
      else if (p.contains('فلاش')) target = 'flash';
      else if (p.contains('سرع') || p.contains('سبيد')) target = 'speed';
      else if (p.contains('ريلز') || p.contains('طولي')) target = 'reels';
      else if (p.contains('كروما') || p.contains('خلفية')) target = 'chroma';
      else target = 'cinema';
    }
    setState(() => _busy = true);
    final out = '${Directory.systemTemp.path}/EditFast_${target}_${DateTime.now().millisecondsSinceEpoch}.mp4';
    String cmd = '-y -i "$_path" -vf "eq=contrast=1.15:saturation=1.25" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (target == 'speed') cmd = '-y -i "$_path" -vf "setpts=0.67*PTS" -af "atempo=1.5" -c:v libx264 -preset ultrafast -c:a aac "$out"';
    if (target == 'silence') cmd = '-y -i "$_path" -af "silenceremove=stop_periods=-1:stop_duration=0.5:stop_threshold=-35dB" -c:v libx264 -preset ultrafast -c:a aac "$out"';
    if (target == 'flash') cmd = '-y -i "$_path" -vf "fade=t=in:st=0:d=0.4:color=white" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (target == 'reels') cmd = '-y -i "$_path" -vf "crop=trunc(ih*9/16/2)*2:trunc(ih/2)*2" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (target == 'chroma') cmd = '-y -i "$_path" -vf "chromakey=0x00FF00:0.1:0.2" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (target == 'retouch') cmd = '-y -i "$_path" -vf "unsharp=5:5:-1.0:5:5:0.0,eq=brightness=0.05" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (target == 'split') cmd = '-y -i "$_path" -vf "split[a][b];[a][b]hstack" -c:v libx264 -preset ultrafast -c:a copy "$out"';

    await FFmpegKit.execute(cmd).then((s) async {
      final rc = await s.getReturnCode();
      setState(() => _busy = false);
      if (ReturnCode.isSuccess(rc)) {
        _msg('تم تنفيذ المونتاج بنجاح!');
        await Share.shareXFiles([XFile(out)], text: 'EditFast Free');
      } else {
        final logs = await s.getAllLogsAsString() ?? 'Error';
        final short = logs.length > 300 ? logs.substring(logs.length - 300) : logs;
        if (mounted) showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('تفاصيل الخطأ'), content: SingleChildScrollView(child: Text(short, textDirection: TextDirection.ltr)), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('حسناً'))]));
      }
    });
  }

  void _msg(String t) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t), backgroundColor: const Color(0xFF1E293B)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0C12), elevation: 0,
        title: Row(children: [Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: const Color(0xFF3B82F6), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 20)), const SizedBox(width: 8), const Text('EditFast', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20))]),
        actions: [Container(margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 14), padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF10B981).withOpacity(0.5))), child: const Center(child: Text('مجاني بالكامل ♾️', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 12))))],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: const Color(0xFF141824), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white10)),
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('مونتاج بنفسك', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(_path == null ? 'اختر فيديو وابدأ التعديل مجاناً' : 'جاهز: $_name', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.white60)),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(onPressed: _busy ? null : _pick, icon: const Icon(Icons.add_circle_outline_rounded, size: 18), label: Text(_path == null ? 'ابدأ ببلاش' : 'تغيير الفيديو'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3B82F6), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
                    ])),
                    const SizedBox(width: 12),
                    Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFF3B82F6).withOpacity(0.15), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.video_call_rounded, size: 40, color: Color(0xFF3B82F6))),
                  ]),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1E1B4B), Color(0xFF141824)], begin: Alignment.topRight, end: Alignment.bottomLeft), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF6366F1).withOpacity(0.4))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Row(children: [Icon(Icons.auto_awesome, color: Color(0xFF818CF8), size: 20), SizedBox(width: 6), Text('EditFast AI (مجاني)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF818CF8)))]),
                    const SizedBox(height: 6),
                    const Text('اكتب التعديل الذي تريده وسيتم تنفيذه فوراً:', style: TextStyle(fontSize: 12, color: Colors.white70)),
                    const SizedBox(height: 12),
                    TextField(controller: _ctrl, decoration: InputDecoration(hintText: 'مثال: قص السكتات، فلاش، ألوان...', hintStyle: const TextStyle(fontSize: 13, color: Colors.white38), filled: true, fillColor: const Color(0xFF0A0C12), contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none), suffixIcon: IconButton(icon: const Icon(Icons.send_rounded, color: Color(0xFF6366F1)), onPressed: _busy ? null : () => _exec('custom', p: _ctrl.text)))),
                    const SizedBox(height: 10),
                    Wrap(spacing: 6, runSpacing: 6, children: _chips.map((c) => ActionChip(label: Text(c, style: const TextStyle(fontSize: 11)), backgroundColor: const Color(0xFF1E293B), onPressed: _busy ? null : () { _ctrl.text = c; _exec('custom', p: c); })).toList()),
                  ]),
                ),
                const SizedBox(height: 22),
                const Text('الأدوات السريعة والمميزات', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
