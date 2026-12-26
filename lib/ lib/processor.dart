import 'dart:io';
import 'package:flutter/material.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:share_plus/share_plus.dart';

class VideoProcessor {
  static Future<void> run({
    required BuildContext context,
    required String videoPath,
    required String id,
    String? prompt,
    required Function(bool) onBusy,
    required Function(String) onMsg,
  }) async {
    String target = id;
    if (prompt != null && prompt.isNotEmpty) {
      if (prompt.contains('سكتات') || prompt.contains('صمت') || prompt.contains('قص')) target = 'silence';
      else if (prompt.contains('فلاش')) target = 'flash';
      else if (prompt.contains('سرع') || prompt.contains('سبيد')) target = 'speed';
      else if (prompt.contains('ريلز') || prompt.contains('طولي')) target = 'reels';
      else if (prompt.contains('كروما') || prompt.contains('خلفية')) target = 'chroma';
      else target = 'cinema';
    }

    onBusy(true);
    final out = '${Directory.systemTemp.path}/EditFast_${target}_${DateTime.now().millisecondsSinceEpoch}.mp4';
    String cmd = '-y -i "$videoPath" -vf "eq=contrast=1.15:saturation=1.25" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (target == 'speed') cmd = '-y -i "$videoPath" -vf "setpts=0.67*PTS" -af "atempo=1.5" -c:v libx264 -preset ultrafast -c:a aac "$out"';
    if (target == 'silence') cmd = '-y -i "$videoPath" -af "silenceremove=stop_periods=-1:stop_duration=0.5:stop_threshold=-35dB" -c:v libx264 -preset ultrafast -c:a aac "$out"';
    if (target == 'flash') cmd = '-y -i "$videoPath" -vf "fade=t=in:st=0:d=0.4:color=white" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (target == 'reels') cmd = '-y -i "$videoPath" -vf "crop=trunc(ih*9/16/2)*2:trunc(ih/2)*2" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (target == 'chroma') cmd = '-y -i "$videoPath" -vf "chromakey=0x00FF00:0.1:0.2" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (target == 'retouch') cmd = '-y -i "$videoPath" -vf "unsharp=5:5:-1.0:5:5:0.0,eq=brightness=0.05" -c:v libx264 -preset ultrafast -c:a copy "$out"';
    if (target == 'split') cmd = '-y -i "$videoPath" -vf "split[a][b];[a][b]hstack" -c:v libx264 -preset ultrafast -c:a copy "$out"';

    await FFmpegKit.execute(cmd).then((s) async {
      final rc = await s.getReturnCode();
      onBusy(false);
      if (ReturnCode.isSuccess(rc)) {
        onMsg('تم تنفيذ المونتاج بنجاح!');
        await Share.shareXFiles([XFile(out)], text: 'EditFast Free');
      } else {
        final logs = await s.getAllLogsAsString() ?? 'Error';
        final short = logs.length > 300 ? logs.substring(logs.length - 300) : logs;
        if (context.mounted) {
          showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('تفاصيل الخطأ'), content: SingleChildScrollView(child: Text(short, textDirection: TextDirection.ltr)), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('حسناً'))]));
        }
      }
    });
  }
}
