import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';

void main() {
  runApp(const FreeEditApp());
}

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
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedVideoPath;
  bool _isProcessing = false;

  final ImagePicker _picker = ImagePicker();

  final List<Map<String, dynamic>> _tools = [
    {
      'id': 'silence',
      'title': 'قص السكتات',
      'subtitle': 'حذف الصمت تلقائياً',
      'icon': Icons.content_cut_rounded,
      'gradient': [const Color(0xFF7C4DFF), const Color(0xFF448AFF)],
    },
    {
      'id': 'speed',
      'title': 'سبيد رامب',
      'subtitle': 'تسريع الفيديو 1.5x',
      'icon': Icons.speed_rounded,
      'gradient': [const Color(0xFFFF4081), const Color(0xFFFF6E40)],
    },
    {
      'id': 'flash',
      'title': 'تأثير فلاش',
      'subtitle': 'وميض سينمائي',
      'icon': Icons.flash_on_rounded,
      'gradient': [const Color(0xFFFFD740), const Color(0xFFFFAB40)],
    },
    {
      'id': 'caption',
      'title': 'كابشن تلقائي',
      'subtitle': 'كتابة الكلام تلقائياً',
      'icon': Icons.subtitles_rounded,
      'gradient': [const Color(0xFF00E676), const Color(0xFF1DE9B6)],
    },
    {
      'id': 'chroma',
      'title': 'إزالة الكروما',
      'subtitle': 'حذف الخلفية الخضراء',
      'icon': Icons.layers_clear_rounded,
      'gradient': [const Color(0xFF00B0FF), const Color(0xFF00E5FF)],
    },
    {
      'id': 'reels',
      'title': 'قص ريلز',
      'subtitle': 'مقاطع قصيرة سريعة',
      'icon': Icons.movie_filter_rounded,
      'gradient': [const Color(0xFFE040FB), const Color(0xFF7C4DFF)],
    },
  ];

  Future<void> _pickVideo() async {
    final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      setState(() {
        _selectedVideoPath = video.path;
      });
      _showSnackBar('تم اختيار الفيديو بنجاح، اختر أداة للتعديل الآن');
    }
  }

  Future<void> _runTool(String toolId) async {
    if (_selectedVideoPath == null) {
      _showSnackBar('اختر فيديو من المعرض أولاً');
      return;
    }

    if (toolId != 'silence' && toolId != 'speed') {
      _showSnackBar('سيتم تفعيل هذه الأداة في التحديث القادم');
      return;
    }

    setState(() => _isProcessing = true);

    final String outputPath =
        '/storage/emulated/0/Download/EditPro_${DateTime.now().millisecondsSinceEpoch}.mp4';

    String command = '';
    if (toolId == 'speed') {
      command =
          '-i "$_selectedVideoPath" -filter_complex "[0:v]setpts=0.67*PTS[v];[0:a]atempo=1.5[a]" -map "[v]" -map "[a]" "$outputPath"';
    } else if (toolId == 'silence') {
      command =
          '-i "$_selectedVideoPath" -af silenceremove=stop_periods=-1:stop_duration=0.5:stop_threshold=-35dB "$outputPath"';
    }

    await FFmpegKit.execute(command).then((session) async {
      final returnCode = await session.getReturnCode();
      setState(() => _isProcessing = false);

      if (ReturnCode.isSuccess(returnCode)) {
        _showSnackBar('تم حفظ الفيديو المعدل في مجلد التنزيلات (Downloads)');
      } else {
        _showSnackBar('فشلت المعالجة، يرجى منح التطبيق إذن الوصول للملفات');
      }
    });
  }

  void _showSnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF252A3D),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'EditPro',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: _isProcessing ? null : _pickVideo,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C4DFF), Color(0xFF536DFE)],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF7C4DFF).withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _selectedVideoPath == null
                              ? Icons.add_circle_outline_rounded
                              : Icons.check_circle_rounded,
                          size: 48,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _selectedVideoPath == null
                              ? 'مشروع جديد (اختر فيديو)'
                              : 'تم تحديد الفيديو بنجاح',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'مجاني بالكامل • بدون علامة مائية',
                          style: TextStyle(fontSize: 13, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'الأدوات السريعة',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 1.15,
                    ),
                    itemCount: _tools.length,
                    itemBuilder: (context, index) {
                      final tool = _tools[index];
                      return InkWell(
                        onTap: _isProcessing ? null : () => _runTool(tool['id']),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF181B28),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: tool['gradient']),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(tool['icon'], color: Colors.white, size: 26),
                              ),
                              const Spacer(),
                              Text(
                                tool['title'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tool['subtitle'],
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white54,
                                ),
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
          if (_isProcessing)
            Container(
              color: Colors.black87,
