import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:yasam_rehberi/screens/camera_detector_screen.dart';
import 'package:yasam_rehberi/screens/sos_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FlutterTts flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await flutterTts.setLanguage("tr-TR");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);
    // Açılış konuşması
    _speak("Erişilebilir Yaşam Rehberine Hoşgeldiniz. Üstteki buton çevreyi tanımlar. Alttaki buton acil durum bildirimleri içindir.");
  }

  Future<void> _speak(String text) async {
    await flutterTts.speak(text);
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Üst Bölüm: Çevreyi Tanı (Görme Engelliler İçin)
            Expanded(
              child: Semantics(
                label: 'Bana Çevreyi Anlat. Etrafınızdaki nesneleri kamera ile tarayıp sesli söyler.',
                button: true,
                child: InkWell(
                  onTap: () {
                    flutterTts.stop();
                    _speak("Çevre tanıma sistemi başlatılıyor.");
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CameraDetectorScreen()),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    color: Colors.blueAccent.shade700,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.visibility, size: 100, color: Colors.white),
                        SizedBox(height: 20),
                        Text(
                          'Çevreyi Tanı',
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Alt Bölüm: Acil Durum / SOS (Konum Gönderme)
            Expanded(
              child: Semantics(
                label: 'Acil Durum. Konumunuzu SMS ile paylaşır.',
                button: true,
                child: InkWell(
                  onTap: () {
                    flutterTts.stop();
                    _speak("Acil Durum sistemi başlatılıyor.");
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SosScreen()),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    color: Colors.redAccent.shade700,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 100, color: Colors.white),
                        SizedBox(height: 20),
                        Text(
                          'Acil Durum (SOS)',
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
