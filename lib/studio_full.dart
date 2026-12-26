  @override
  Widget build(BuildContext context) {
    final dur = _vc?.value.duration ?? Duration.zero;
    final pos = _vc?.value.position ?? Duration.zero;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A0C),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0A0A0C), elevation: 0,
          leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white), onPressed: () => Navigator.pop(context)),
          title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('مونتاج جديد', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
            Text('${_fmt(dur)} • 1080×1920', style: const TextStyle(fontSize: 11, color: Colors.white54)),
          ]),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: ElevatedButton.icon(
                onPressed: _busy ? null : () => Share.shareXFiles([XFile(_path)], text: 'EditFast Free'),
                icon: const Icon(Icons.upload_rounded, color: Colors.black, size: 18),
                label: const Text('تصدير', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE5C158), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: Center(
                    child: _vc != null && _vc!.value.isInitialized
                        ? Stack(alignment: Alignment.center, children: [
                            AspectRatio(aspectRatio: _vc!.value.aspectRatio, child: VideoPlayer(_vc!)),
                            if (_overlayText.isNotEmpty)
                              Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)), child: Text(_overlayText, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))),
                          ])
                        : const CircularProgressIndicator(color: Color(0xFFE5C158)),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: const Color(0xFF1A1812), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5C158).withOpacity(0.35))),
                  child: Row(children: [
                    const Icon(Icons.content_cut, color: Color(0xFFE5C158), size: 18),
                    const SizedBox(width: 8),
                    const Expanded(child: Text('القص التلقائي: شيل السكتات من الفيديو في ثواني — ببلاش', style: TextStyle(color: Colors.white, fontSize: 11))),
                    ElevatedButton(
                      onPressed: _busy ? null : () => _apply('silence', title: 'قص السكتات'),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE5C158), foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), minimumSize: Size.zero),
                      child: const Text('قص دلوقتي', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('${_fmt(dur)} / ${_fmt(pos)}', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                    CircleAvatar(backgroundColor: Colors.white, radius: 18, child: IconButton(padding: EdgeInsets.zero, icon: Icon(_vc?.value.isPlaying == true ? Icons.pause : Icons.play_arrow, color: Colors.black), onPressed: () => setState(() => _vc!.value.isPlaying ? _vc!.pause() : _vc!.play()))),
                    IconButton(icon: Icon(Icons.undo, color: _history.length > 1 ? Colors.white : Colors.white24, size: 20), onPressed: _history.length > 1 ? _undo : null),
                  ]),
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      color: const Color(0xFF111114),
                      child: Column(children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: const [
                          Text('0:00', style: TextStyle(color: Colors.white38, fontSize: 10)),
                          Text('0:02', style: TextStyle(color: Colors.white38, fontSize: 10)),
                          Text('0:04', style: TextStyle(color: Colors.white38, fontSize: 10)),
                          Text('0:06', style: TextStyle(color: Colors.white38, fontSize: 10)),
                        ]),
                        const SizedBox(height: 4),
                        Row(children: [
                          GestureDetector(
                            onTap: () { setState(() => _muted = !_muted); _vc?.setVolume(_muted ? 0 : 1); },
                            child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFF1E1E22), borderRadius: BorderRadius.circular(8)), child: Column(children: [Icon(_muted ? Icons.volume_off : Icons.volume_up, color: Colors.white70, size: 18), const Text('كتم', style: TextStyle(color: Colors.white60, fontSize: 9))])),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              height: 44,
                              decoration: BoxDecoration(color: const Color(0xFF222226), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white12)),
                              child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: List.generate(18, (index) => Container(width: 3, height: (index % 3 + 1) * 10.0, color: const Color(0xFFE5C158).withOpacity(0.7)))),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 6),
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          OutlinedButton.icon(onPressed: () => _openTextDialog('أضف نصاً'), icon: const Icon(Icons.add, size: 14, color: Colors.white70), label: const Text('أضف نص', style: TextStyle(color: Colors.white70, fontSize: 11)), style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white12))),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(onPressed: _pickAudio, icon: const Icon(Icons.music_note, size: 14, color: Color(0xFFF472B6)), label: const Text('أضف صوت', style: TextStyle(color: Color(0xFFF472B6), fontSize: 11)), style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFF472B6).withOpacity(0.3)))),
                        ]),
                      ]),
                    ),
                    Container(width: 2, height: 125, color: const Color(0xFFE5C158)),
                  ],
                ),
                Container(
                  height: 92,
                  color: const Color(0xFF0A0A0C),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    itemCount: AppTools.all.length,
                    itemBuilder: (c, i) {
                      final t = AppTools.all[i];
                      final isNew = t['new'] as bool;
                      return GestureDetector(
                        onTap: _busy ? null : () => _apply(t['id'] as String, title: t['t'] as String),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Column(children: [
                                Container(
                                  width: 48, height: 48,
                                  decoration: BoxDecoration(color: const Color(0xFF1A1A1E), borderRadius: BorderRadius.circular(14), border: Border.all(color: Color(t['c'] as int).withOpacity(0.4))),
                                  child: Icon(t['i'] as IconData, color: Color(t['c'] as int), size: 22),
                                ),
                                const SizedBox(height: 5),
                                SizedBox(width: 58, child: Text(t['t'] as String, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 10))),
                              ]),
                              if (isNew)
                                Positioned(top: -4, right: -2, child: Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: const Color(0xFF27272A), borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.white24)), child: const Text('جديد', style: TextStyle(color: Colors.white70, fontSize: 8)))),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
