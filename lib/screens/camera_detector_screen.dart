import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';

class CameraDetectorScreen extends StatefulWidget {
  const CameraDetectorScreen({super.key});

  @override
  State<CameraDetectorScreen> createState() => _CameraDetectorScreenState();
}

class _CameraDetectorScreenState extends State<CameraDetectorScreen> {
  CameraController? _cameraController;
  final FlutterTts _flutterTts = FlutterTts();
  late ObjectDetector _objectDetector;
  bool _isDetecting = false;
  String _lastSpoken = "";
  DateTime _lastSpeakTime = DateTime.now();

  // Basit Offline Çeviri Sözlüğü
  final Map<String, String> _trDictionary = {
    'Chair': 'Sandalye',
    'Table': 'Masa',
    'Computer': 'Bilgisayar',
    'Laptop': 'Dizüstü Bilgisayar',
    'Phone': 'Telefon',
    'Person': 'İnsan',
    'Cup': 'Bardak',
    'Bottle': 'Şişe',
    'Car': 'Araba',
    'Door': 'Kapı',
    'Window': 'Pencere',
    'Bed': 'Yatak',
    'Couch': 'Koltuk',
    'Book': 'Kitap',
    'Pen': 'Kalem',
    'Shoe': 'Ayakkabı',
    'Bag': 'Çanta'
  };

  @override
  void initState() {
    super.initState();
    _initializeDetector();
    _initializeCamera();
    _speak("Kamera başlatılıyor. Lütfen cihazınızı etrafa doğru tutun.");
  }

  void _initializeDetector() {
    // Mobil cihazın işlemcisinde çalışacak "Base" model (internetsiz)
    final options = ObjectDetectorOptions(
      mode: DetectionMode.stream,
      classifyObjects: true,
      multipleObjects: false,
    );
    _objectDetector = ObjectDetector(options: options);
  }

  Future<void> _speak(String text) async {
    await _flutterTts.setLanguage("tr-TR");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.speak(text);
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _speak("Kamera bulunamadı.");
        return;
      }
      _cameraController = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      if (!mounted) return;

      _cameraController!.startImageStream((CameraImage image) {
        if (!_isDetecting) {
          _isDetecting = true;
          _processImage(image);
        }
      });
      setState(() {});
    } catch (e) {
      _speak("Kamera açılamadı.");
    }
  }

  Future<void> _processImage(CameraImage image) async {
    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final Size imageSize = Size(image.width.toDouble(), image.height.toDouble());
      final camera = _cameraController!.description;
      final imageRotation = InputImageRotationValue.fromRawValue(camera.sensorOrientation) ?? InputImageRotation.rotation0deg;
      final inputImageFormat = InputImageFormatValue.fromRawValue(image.format.raw) ?? InputImageFormat.nv21;

      final inputImageData = InputImageMetadata(
        size: imageSize,
        rotation: imageRotation,
        format: inputImageFormat,
        bytesPerRow: image.planes[0].bytesPerRow,
      );

      final inputImage = InputImage.fromBytes(bytes: bytes, metadata: inputImageData);
      final List<DetectedObject> objects = await _objectDetector.processImage(inputImage);

      for (DetectedObject detectedObject in objects) {
        if (detectedObject.labels.isNotEmpty) {
          final String englishLabel = detectedObject.labels.first.text;
          final double confidence = detectedObject.labels.first.confidence;

          if (confidence > 0.65) {
            String turkishLabel = _trDictionary[englishLabel] ?? 'Bir nesne';
            
            // Aynı nesneyi üst üste sürekli okumaması için bekleme süresi
            if (_lastSpoken != turkishLabel || DateTime.now().difference(_lastSpeakTime).inSeconds > 4) {
              _lastSpoken = turkishLabel;
              _lastSpeakTime = DateTime.now();
              await _speak("$turkishLabel tespit edildi.");
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Error detecting objects: $e");
    } finally {
      _isDetecting = false;
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _objectDetector.close();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_cameraController!),
          // Görme engelli kişi ekranın parlaklığına ihtiyaç duymayabilir ancak 
          // az gören (Low-vision) bireyler için büyük geri dön butonu.
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Semantics(
                  label: 'Ana Ekrana Dön',
                  button: true,
                  child: FloatingActionButton(
                    backgroundColor: Colors.deepPurple,
                    onPressed: () {
                      _speak("Ana ekrana dönülüyor.");
                      Navigator.pop(context);
                    },
                    child: const Icon(Icons.close, size: 36, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
