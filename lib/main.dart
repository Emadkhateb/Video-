import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ffmpeg_kit_flutter_min_gpl/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_min_gpl/return_code.dart';

void main() {
  runApp(const FreeEditApp());
}

class FreeEditApp extends StatelessWidget {
  const FreeEditApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مونتاج برو المجاني',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F111A),
        primaryColor: const Color(0xFF6C63FF),
        cardColor: const Color(0xFF1A1D2D),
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
  String _statusMessage = 'لم يتم اختيار فيديو بعد';

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickVideo() async {
    final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      setState(() {
        _selectedVideoPath = video.path;
        _statusMessage = 'تم اختيار الفيديو بنجاح وجاهز للتعديل';
      });
    }
  }

  Future<void> _processVideo(String toolType) async {
    if (_selectedVideoPath == null) {
      _showAlert('يرجى اختيار فيديو من الاستوديو أولاً');
      return;
    }

    setState(() {
      _isProcessing = true;
      _statusMessage = 'جاري معالجة الفيديو، يرجى الانتظار...';
    });

    final String outputPath =
        '/storage/emulated/0/Download/edited_${DateTime.now().millisecondsSinceEpoch}.mp4';

    String command = '';
    if (toolType == 'speed') {
      // تسريع الفيديو والصوت بمقدار 1.5x
      command =
          '-i "$_selectedVideoPath" -filter_complex "[0:v]setpts=0.67*PTS[v];[0:a]atempo=1.5[a]" -map "[v]" -map "[a]" "$outputPath"';
    } else if (toolType == 'silence') {
      // قص السكتات تلقائياً
      command =
          '-i "$_selectedVideoPath" -af silenceremove=stop_periods=-1:stop_duration=0.5:stop_threshold=-35dB "$outputPath"';
    } else {
      _showAlert('هذه الأداة قيد التطوير وستضاف قريباً');
      setState(() => _isProcessing = false);
      return;
    }

    await FFmpegKit.execute(command).then((session) async {
      final returnCode = await session.getReturnCode();
      setState(() {
        _isProcessing = false;
        if (ReturnCode.isSuccess(returnCode)) {
          _statusMessage = 'تمت المعالجة بنجاح! حُفظ الفيديو في مجلد التنزيلات (Downloads)';
          _showAlert('تم حفظ الفيديو المعدل بنجاح في مجلد Downloads');
        } else {
          _statusMessage = 'حدث خطأ أثناء المعالجة، تأكد من منح التطبيق إذن الوصول للملفات';
          _showAlert('فشلت المعالجة، يرجى منح إذن التخزين للتطبيق من إعدادات الهاتف');
        }
      });
    });
  }

  void _showAlert(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg, style: const TextStyle(fontSize: 16))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مونتاج برو (مجاني)', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xFF1A1D2D),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              label: 'اختر فيديو من الاستوديو للبدء',
              child: ElevatedButton.icon(
                onPressed: _isProcessing ? null : _pickVideo,
                icon: const Icon(Icons.video_library, size: 28),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                  child: Text('1. اختر فيديو من الاستوديو', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D2D),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.amberAccent),
                ),
              ),
            ),
            if (_isProcessing) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: 20),
            const Text('2. اختر أداة التعديل:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  _buildToolCard(
                    title: 'قص السكتات تلقائياً (جاهز)',
                    desc: 'حذف فترات الصمت من الفيديو وحفظه في التنزيلات',
                    icon: Icons.content_cut,
                    color: const Color(0xFF6C63FF),
                    onTap: () => _processVideo('silence'),
                  ),
                  _buildToolCard(
                    title: 'تسريع الفيديو 1.5x (جاهز)',
                    desc: 'تسريع الفيديو والصوت مع الحفاظ على وضوح النبرة',
                    icon: Icons.speed,
                    color: const Color(0xFFFF6584),
                    onTap: () => _processVideo('speed'),
                  ),
                  _buildToolCard(
                    title: 'كابشن تلقائي (قريباً)',
                    desc: 'تحويل الكلام إلى نص مكتوب',
                    icon: Icons.subtitles,
                    color: const Color(0xFF43E97B),
                    onTap: () => _processVideo('caption'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolCard({
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: '$title. $desc',
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(0.2),
            child: Icon(icon, color: color),
          ),
          title: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          subtitle: Text(desc, style: const TextStyle(color: Colors.white70)),
          trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          onTap: _isProcessing ? null : onTap,
        ),
      ),
    );
  }
}
