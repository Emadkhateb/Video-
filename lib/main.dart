import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:share_plus/share_plus.dart';

void main() => runApp(const EditFastCloneApp());

class EditFastCloneApp extends StatelessWidget {
  const EditFastCloneApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EditFast Free',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0C12),
        primaryColor: const Color(0xFF3B82F6),
        cardColor: const Color(0xFF141824),
      ),
      home: const Directionality(textDirection: TextDirection.rtl, child: MainEditorScreen()),
    );
  }
}

class MainEditorScreen extends StatefulWidget {
  const MainEditorScreen({super.key});
  @override
  State<MainEditorScreen> createState() => _MainEditorScreenState();
}

class _MainEditorScreenState extends State<MainEditorScreen> {
  String? _videoPath;
  String? _lastProjectName;
  bool _busy = false;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _aiPromptCtrl = TextEditingController();

  final List<String> _aiChips = ['قص السكتات', 'فلاش', 'ألوان سينمائية', 'تسريع 1.5x', 'ريلز 9:16', 'كروما'];

  final List<Map<String, dynamic>> _quickTools = [
    {'id': 'silence', 'title': 'قص السكتات', 'icon': Icons.content_cut_rounded, 'color': 0xFF3B82F6},
    {'id': 'flash', 'title': 'فلاش', 'icon': Icons.flash_on_rounded, 'color': 0xFFF59E0B},
    {'id': 'cinema', 'title': 'لوكات سينمائية', 'icon': Icons.movie_filter_rounded, 'color': 0xFF8B5CF6},
    {'id': 'chroma', 'title': 'إزالة الكروما', 'icon': Icons.layers_clear_rounded, 'color': 0xFF10B981},
    {'id': 'speed', 'title': 'سبيد رامب', 'icon': Icons.speed_rounded, 'color': 0xFFEC4899},
    {'id': 'reels', 'title': 'ريلز من فيديو', 'icon': Icons.crop_portrait_rounded, 'color': 0xFF06B6D4},
    {'id': 'retouch', 'title': 'ريتاتش الوش', 'icon': Icons.face_retouching_natural, 'color': 0xFFF43F5E},
    {'id': 'split', 'title': 'تقسيم الشاشة', 'icon': Icons.view_column_rounded, 'color': 0xFF6366F1},
  ];

  Future<void> _pickVideo() async {
    final XFile? v = await _picker.pickVideo(source: ImageSource.gallery);
    if (v != null) {
      setState(() {
        _videoPath = v.path;
        _lastProjectName = v.name;
      });
      _msg('تم تحميل الفيديو! اختر أداة أو اكتب أمر المونتاج الذكي');
    }
  }

  Future<void> _executeCommand(String id, {String? customPrompt}) async {
    if (_videoPath == null) {
      await _pickVideo();
      if (_videoPath == null) return;
    }

    String targetId = id;
    if (customPrompt != null && customPrompt.isNotEmpty) {
      if (customPrompt.contains('سكتات') || customPrompt.contains('صمت') || customPrompt.contains('قص')) targetId = 'silence';
      else if (customPrompt.contains('فلاش')) targetId = 'flash';
      else if (customPrompt.contains('سرع') || customPrompt.contains('سبيد')) targetId = 'speed';
      else if (customPrompt.contains('ريلز') || customPrompt.contains('طولي')) targetId = 'reels';
      else if (customPrompt.contains('كروما') || customPrompt.contains('خلفية')) targetId = 'chroma';
      else targetId = 'cinema';
    }

    setState(() => _busy = true);
    final dir = Directory.systemTemp.path;
    final out = '$dir/EditFast_${targetId}_${DateTime.now().millisecondsSinceEpoch}.mp4';

    String cmd = '-y -i "$_videoPath" -vf "eq=contrast=1.15:saturation=1.25" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (targetId == 'speed') cmd = '-y -i "$_videoPath" -vf "setpts=0.67*PTS" -af "atempo=1.5" -c:v libx264 -preset ultrafast -c:a aac "$out"';
    if (targetId == 'silence') cmd = '-y -i "$_videoPath" -af "silenceremove=stop_periods=-1:stop_duration=0.5:stop_threshold=-35dB" -c:v libx264 -preset ultrafast -c:a aac "$out"';
    if (targetId == 'flash') cmd = '-y -i "$_videoPath" -vf "fade=t=in:st=0:d=0.4:color=white" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (targetId == 'reels') cmd = '-y -i "$_videoPath" -vf "crop=trunc(ih*9/16/2)*2:trunc(ih/2)*2" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (targetId == 'chroma') cmd = '-y -i "$_videoPath" -vf "chromakey=0x00FF00:0.1:0.2" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (targetId == 'retouch') cmd = '-y -i "$_videoPath" -vf "unsharp=5:5:-1.0:5:5:0.0,eq=brightness=0.05" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (targetId == 'split') cmd = '-y -i "$_videoPath" -vf "split[a][b];[a][b]hstack" -c:v libx264 -preset ultrafast -c:a copy "$out"';

    await FFmpegKit.execute(cmd).then((s) async {
      final rc = await s.getReturnCode();
      setState(() => _busy = false);
      if (ReturnCode.isSuccess(rc)) {
        _msg('تم تنفيذ المونتاج بنجاح!');
        await Share.shareXFiles([XFile(out)], text: 'تم التصميم عبر EditFast المجاني');
      } else {
        final logs = await s.getAllLogsAsString() ?? 'خطأ غير معروف';
        final shortLog = logs.length > 300 ? logs.substring(logs.length - 300) : logs;
        if (mounted) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('تفاصيل الخطأ'),
              content: SingleChildScrollView(child: Text(shortLog, textDirection: TextDirection.ltr)),
              actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('حسناً'))],
            ),
          );
        }
      }
    });
  }

  void _msg(String t) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t), backgroundColor: const Color(0xFF1E293B)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0C12),
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: const Color(0xFF3B82F6), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
            const Text('EditFast', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF10B981).withOpacity(0.5)),
            ),
            child: const Center(
              child: Text('مجاني بالكامل ♾️', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. بطاقة مونتاج بنفسك (مثل الشاشة الثالثة في EditFast)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141824),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('مونتاج بنفسك', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(
                              _videoPath == null ? 'اختر فيديو وابدأ التعديل مجاناً' : 'الفيديو جاهز: $_lastProjectName',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: Colors.white60),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: _busy ? null : _pickVideo,
                              icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                              label: Text(_videoPath == null ? 'ابدأ ببلاش' : 'تغيير الفيديو'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF3B82F6),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.video_call_rounded, size: 40, color: Color(0xFF3B82F6)),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 2. بطاقة المونتاج الذكي EditFast AI (مجاني بدون كريديت)
