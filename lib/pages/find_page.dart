import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import 'search_page.dart';

class FindPage extends StatefulWidget {
  const FindPage({super.key});

  @override
  State<FindPage> createState() => _FindPageState();
}

class _FindPageState extends State<FindPage> {
  late stt.SpeechToText _speech;
  bool _listening = false;
  String _text = "กดไมค์เพื่อเริ่มค้นหาด้วยเสียง";

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  Future<void> _listenToggle() async {
    if (!_listening) {
      final ok = await _speech.initialize();
      if (!ok) return;
      setState(() {
        _listening = true;
        _text = "กำลังฟัง… พูดชื่อเพลงหรือศิลปิน";
      });
      String heard = "";
      await _speech.listen(
        localeId: "th_TH",
        onResult: (res) {
          heard = res.recognizedWords.trim();
          setState(() => _text = heard.isEmpty ? _text : heard);
        },
      );
    } else {
      await _speech.stop();
      setState(() => _listening = false);

      final raw = _text.trim();
      if (raw.isEmpty || raw == "กดไมค์เพื่อเริ่มค้นหาด้วยเสียง") return;

      var q = raw;
      if (q.startsWith("เล่น ")) q = q.substring(4);
      if (q.startsWith("ค้นหา ")) q = q.substring(6);

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SearchPage(initialQuery: q)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find')),
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          width: 300,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 6),
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _listening ? "กำลังฟังคำสั่งของคุณ" : "แตะเพื่อเริ่มค้นหาด้วยเสียง",
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                _text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 18),
              Icon(
                Icons.graphic_eq,
                size: 84,
                color: _listening ? const Color.fromARGB(255, 116, 114, 119) : Colors.grey,
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: _listenToggle,
                child: CircleAvatar(
                  radius: 34,
                  backgroundColor:
                      _listening ? Colors.red : const Color.fromARGB(255, 126, 123, 132),
                  child: Icon(
                    _listening ? Icons.stop : Icons.mic,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
