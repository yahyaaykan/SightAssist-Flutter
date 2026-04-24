import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  final FlutterTts flutterTts = FlutterTts();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _speak("Acil Durum Ekranındasınız. Konumunuzu SMS ile göndermek için ekrana dokunun.");
  }

  Future<void> _speak(String text) async {
    await flutterTts.setLanguage("tr-TR");
    await flutterTts.speak(text);
  }

  Future<void> _sendSos() async {
    setState(() {
      _isLoading = true;
    });
    await _speak("Konumunuz bulunuyor, lütfen bekleyin.");

    try {
      // Konum izni kontrolü
      var status = await Permission.location.request();
      if (status.isGranted) {
        Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);
        
        String mapLink = "https://maps.google.com/?q=${position.latitude},${position.longitude}";
        String message = "ACİL DURUM! Lütfen bana yardım edin. Şu anki konumum: $mapLink";
        
        // SMS Gönderme 
        final Uri smsLaunchUri = Uri(
          scheme: 'sms',
          path: '', // 112 veya yakınınızın numarası girilebilir
          queryParameters: <String, String>{
            'body': message,
          },
        );
        
        await _speak("Konum bulundu. Mesaj uygulaması açılıyor. Lütfen gönder tuşuna basınız.");
        if (await canLaunchUrl(smsLaunchUri)) {
          await launchUrl(smsLaunchUri);
        } else {
          await _speak("Mesaj uygulaması açılamadı.");
        }
      } else {
        await _speak("Konum izni reddedildi. Lütfen ayarlardan izin verin.");
      }
    } catch (e) {
      await _speak("Bir hata oluştu. Konum alınamıyor.");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Acil Durum'),
        backgroundColor: Colors.redAccent.shade700,
      ),
      body: Semantics(
        label: 'Dikkat! Acil durum konumunuzu SMS ile göndermek için ekrandaki büyük butona çift tıklayın.',
        button: true,
        child: InkWell(
          onTap: _isLoading ? null : _sendSos,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.red,
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.sos_rounded, size: 150, color: Colors.white),
                    SizedBox(height: 30),
                    Text(
                      'YARDIM İSTE\n(KONUM GÖNDER)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
          ),
        ),
      ),
    );
  }
}
