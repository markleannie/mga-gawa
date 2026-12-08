import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Minimal speech-engine contract.
///
/// Keeping narration behind an interface means the reader can be tested
/// without a platform text-to-speech engine, and a different engine could be
/// swapped in later.
abstract class SpeechEngine {
  Future<void> configure({required String languageCode, required double rate});

  Future<void> speak(String text);

  Future<void> stop();
}

/// On-device text-to-speech implementation.
class TtsSpeechEngine implements SpeechEngine {
  TtsSpeechEngine([FlutterTts? engine]) : _engine = engine ?? FlutterTts();

  final FlutterTts _engine;

  @override
  Future<void> configure({
    required String languageCode,
    required double rate,
  }) async {
    if (await _engine.isLanguageAvailable(languageCode) != true ||
        await _engine.setLanguage(languageCode) != 1) {
      throw UnsupportedError('The requested language is unavailable');
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final voices = await _engine.getVoices as List<dynamic>;
      Map<String, String>? installedVoice;
      for (final candidate in voices.whereType<Map>()) {
        final locale = candidate['locale']?.toString();
        if (locale?.replaceAll('_', '-').toLowerCase() ==
                languageCode.toLowerCase() &&
            candidate['network_required']?.toString() == '0' &&
            !(candidate['features']?.toString() ?? '')
                .contains('notInstalled') &&
            candidate['name'] != null) {
          installedVoice = {
            'name': candidate['name'].toString(),
            'locale': locale!
          };
          break;
        }
      }
      if (installedVoice == null ||
          await _engine.setVoice(installedVoice) != 1) {
        throw UnsupportedError('An installed offline voice is required');
      }
    }
    await _engine.setSpeechRate(rate);
    await _engine.awaitSpeakCompletion(true);
  }

  @override
  Future<void> speak(String text) async {
    if (await _engine.speak(text) != 1) {
      throw StateError('Speech could not start');
    }
  }

  @override
  Future<void> stop() => _engine.stop();
}

/// Narrates story pages aloud.
///
/// Narration is a local convenience: if the device has no usable engine the
/// app reports it instead of failing, and reading continues silently.
class NarrationService extends ChangeNotifier {
  NarrationService({SpeechEngine? engine, String languageCode = 'fil-PH'})
      : _engine = engine ?? TtsSpeechEngine(),
        _languageCode = languageCode;

  final SpeechEngine _engine;
  final String _languageCode;

  bool _isSpeaking = false;
  bool _isAvailable = true;
  int? _speakingPageNumber;
  String? _errorMessage;
  int _request = 0;
  int _settingsRequest = 0;
  bool _disposed = false;

  bool get isSpeaking => _isSpeaking;
  bool get isAvailable => _isAvailable;

  /// 1-based page currently being narrated, or null when silent.
  int? get speakingPageNumber => _speakingPageNumber;

  String? get errorMessage => _errorMessage;

  bool isSpeakingPage(int pageNumber) =>
      _isSpeaking && _speakingPageNumber == pageNumber;

  /// Applies the child's reading preferences to the speech engine.
  Future<void> applySettings({double rate = 0.45}) async {
    final request = ++_settingsRequest;
    try {
      await _engine.configure(languageCode: _languageCode, rate: rate);
      if (_disposed || request != _settingsRequest) return;
      _isAvailable = true;
      _errorMessage = null;
    } catch (_) {
      if (_disposed || request != _settingsRequest) return;
      // A missing or limited engine should not break the reader.
      _isAvailable = false;
      _errorMessage =
          'Hindi available ang pagbasa nang malakas. Tingnan kung may naka-install na Filipino voice sa mga setting ng device.';
    }
    notifyListeners();
  }

  Future<void> speakPage(
      {required int pageNumber, required String text}) async {
    if (_disposed || text.trim().isEmpty) return;

    // Stop first so tapping narration on a new page never overlaps speech.
    final request = ++_request;
    try {
      await _engine.stop();
    } catch (_) {/* No speech to stop. */}
    if (_disposed || request != _request) return;
    if (!_isAvailable) {
      notifyListeners();
      return;
    }

    try {
      _isSpeaking = true;
      _speakingPageNumber = pageNumber;
      _errorMessage = null;
      notifyListeners();

      await _engine.speak(text);
    } catch (_) {
      if (_disposed || request != _request) return;
      _isAvailable = false;
      _errorMessage =
          'Hindi available ang pagbasa nang malakas sa device na ito.';
    } finally {
      if (!_disposed && request == _request) {
        _isSpeaking = false;
        _speakingPageNumber = null;
        notifyListeners();
      }
    }
  }

  Future<void> stop({bool notify = true}) async {
    ++_request;
    if (_isSpeaking) {
      _isSpeaking = false;
      _speakingPageNumber = null;
      if (notify && !_disposed) notifyListeners();
    }
    try {
      await _engine.stop();
    } catch (_) {
      // Nothing to stop if the engine never started.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    ++_request;
    ++_settingsRequest;
    // Platform stop is best effort and must not notify a disposed provider.
    stop(notify: false);
    super.dispose();
  }
}
