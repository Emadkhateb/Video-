import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';

void main() => runApp(const FreeEditApp());

class FreeEditApp extends StatelessWidget {
  const FreeEditApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EditPro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0F17),
        primaryColor: const Color(0xFF7C4DFF),
        cardColor: const Color(0xFF181B28),
      ),
      home: const Directionality(textDirection: TextDirection.rtl, child: HomeScreen()),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _videoPath;
  bool _busy = false;
  final ImagePicker _picker = ImagePicker();

  final List<Map<String, dynamic>> _tools = [
    {'id': 'silence', 'title': 'قص السكتات', 'sub': 'حذف الصمت تلقائياً', 'icon': Icons.content_cut_rounded, 'c1': 0xFF7C4DFF, 'c2': 0xFF448AFF},
    {'id': 'speed', 'title': 'سبيد رامب', 'sub': 'تسريع الفيديو 1.5x', 'icon': Icons.speed_rounded, 'c1': 0xFFFF4081, 'c2': 0xFFFF6E40},
    {'id': 'flash', 'title': 'تأثير فلاش', 'sub': 'وميض سينمائي', 'icon': Icons.flash_on_rounded, 'c1': 0xFFFFD740, 'c2': 0xFFFFAB40},
    {'id': 'reels', 'title': 'قص ريلز', 'sub': 'أبعاد 9:16 طولي', 'icon': Icons.movie_filter_rounded, 'c1': 0xFFE040FB, 'c2': 0xFF7C4DFF},
    {'id': 'chroma', 'title': 'إزالة الكروما', 'sub': 'حذف الخلفية الخضراء', 'icon': Icons.layers_clear_rounded, 'c1': 0xFF00B0FF, 'c2': 0xFF00E5FF},
    {'id': 'cinema', 'title': 'فلاتر سينمائية', 'sub': 'تحسين ألوان الفيديو', 'icon': Icons.auto_awesome_rounded, 'c1': 0xFF00E676, 'c2': 0xFF1DE9B6},
  ];

  Future<void> _pick() async {
    final XFile? v = await _picker.pickVideo(source: ImageSource.gallery);
    if (v != null) {
      setState(() => _videoPath = v.path);
      _msg('تم اختيار الفيديو بنجاح، اختر أداة الآن');
    }
  }

  Future<void> _run(String id) async {
    if (_videoPath == null) {
      _msg('اختر فيديو من المعرض أولاً');
      return;
    }
    setState(() => _busy = true);
    final out = '/storage/emulated/0/Download/EditPro_${id}_${DateTime.now().millisecondsSinceEpoch}.mp4';
    String cmd = '-i "$_videoPath" -c copy "$out"';
    if (id == 'speed') cmd = '-i "$_videoPath" -filter_complex "[0:v]setpts=0.67*PTS[v];[0:a]atempo=1.5[a]" -map "[v]" -map "[a]" "$out"';
    if (id == 'silence') cmd = '-i "$_videoPath" -af silenceremove=stop_periods=-1:stop_duration=0.5:stop_threshold=-35dB "$out"';
    if (id == 'flash') cmd = '-i "$_videoPath" -vf "fade=t=in:st=0:d=0.4:color=white" -c:a copy "$out"';
    if (id == 'reels') cmd = '-i "$_videoPath" -vf "crop=ih*9/16:ih" -c:a copy "$out"';
    if (id == 'chroma') cmd = '-i "$_videoPath" -vf "chromakey=0x00FF00:0.1:0.2" -c:a copy "$out"';
    if (id == 'cinema') cmd = '-i "$_videoPath" -vf "eq=contrast=1.15:saturation=1.25:brightness=0.03" -c:a copy "$out"';

    await FFmpegKit.execute(cmd).then((s) async {
      final rc = await s.getReturnCode();
      setState(() => _busy = false);
      _msg(ReturnCode.isSuccess(rc) ? 'تم الحفظ بنجاح في مجلد التنزيلات' : 'فشلت المعالجة، امنح التطبيق إذن التخزين');
    });
  }

  void _msg(String t) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('EditPro', style: TextStyle(fontWeight: FontWeight.w900)), centerTitle: true, backgroundColor: Colors.transparent, elevation: 0),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: _busy ? null : _pick,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF7C4DFF), Color(0xFF536DFE)]),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Icon(_videoPath == null ? Icons.add_circle_outline_rounded : Icons.check_circle_rounded, size: 42, color: Colors.white),
                        const SizedBox(height: 8),
                        Text(_videoPath == null ? 'مشروع جديد (اختر فيديو)' : 'تم تحديد الفيديو بنجاح', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 4),
                        const Text('مجاني بالكامل • بدون علامة مائية', style: TextStyle(fontSize: 13, color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('الأدوات السريعة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.95),
                    itemCount: _tools.length,
                    itemBuilder: (c, i) {
                      final t = _tools[i];
                      return InkWell(
                        onTap: _busy ? null : () => _run(t['id']),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: const Color(0xFF181B28), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white10)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(t['c1']), Color(t['c2'])]), borderRadius: BorderRadius.circular(12)),
                                child: Icon(t['icon'], color: Colors.white, size: 24),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t['title'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text(t['sub'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.white54)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          if (_busy)
            Container(
              color: Colors.black87,
              child: const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(color: Color(0xFF7C4DFF)), SizedBox(height: 16), Text('جاري معالجة الفيديو...', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))])),
            ),
        ],
      ),
    );
  }
}
