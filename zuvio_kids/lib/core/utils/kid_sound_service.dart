import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/utils/app_logger.dart';

/// Centralised sound helper used by kid screens.
///
/// * [speak]            — TTS: read a text string aloud.
/// * [playAnimalSound]  — Play a bundled animal sound asset; falls back to
///                        TTS onomatopoeia if the asset is missing or playback
///                        fails.
/// * [playAnimalSoundThenName] — Play the animal sound, then say its name.
/// * [stop]             — Stop any currently playing TTS or audio.
///
/// Uses a singleton so both TTS and the audio player are initialised once.
class KidSoundService {
  KidSoundService._();

  static final KidSoundService instance = KidSoundService._();

  // ── TTS ──────────────────────────────────────────────────────────────────
  final FlutterTts _tts = FlutterTts();
  bool _ttsInitialised = false;

  // ── Audio players ─────────────────────────────────────────────────────────
  final AudioPlayer _player = AudioPlayer();
  final AudioPlayer _clappingPlayer = AudioPlayer();

  // ── Onomatopoeia fallback map (used when WAV asset is unavailable) ────────
  static const Map<String, String> _animalOnomatopoeia = {
    CommonKeys.idFriendPanda: 'Mmm… mrrr!',
    CommonKeys.idFriendBunny: 'Squeak squeak!',
    CommonKeys.idFriendLion: 'Roaarrr!',
    CommonKeys.idFriendFrog: 'Ribbit ribbit!',
    CommonKeys.idFriendCat: 'Meow!',
    CommonKeys.idFriendDog: 'Woof woof!',
  };

  // ── TTS initialisation ───────────────────────────────────────────────────

  /// Initialise the TTS engine once (language, rate, pitch).
  Future<void> _ensureTtsInit() async {
    if (_ttsInitialised) return;
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.40); // Slow & clear for kids
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.20); // Slightly higher — sounds friendlier
      await _tts.awaitSpeakCompletion(true);
      _ttsInitialised = true;
    } catch (e) {
      AppLogger.error('KidSoundService: TTS init failed', e);
    }
  }

  // ── Playback tracking ────────────────────────────────────────────────────
  /// Pause between an animal's sound and its spoken name.
  static const Duration _nameDelay = Duration(milliseconds: 250);

  /// Goes up whenever something new plays or everything is stopped, so older
  /// playback can tell it was replaced and must stay quiet.
  int _playbackId = 0;

  // ── Mute State ────────────────────────────────────────────────────────────
  bool _isMuted = false;
  bool get isMuted => _isMuted;

  /// Toggles mute on/off and silences any current audio if muting.
  void toggleMute() {
    _isMuted = !_isMuted;
    if (_isMuted) {
      stop();
    }
  }

  /// Sets mute state explicitly.
  void setMuted(bool muted) {
    _isMuted = muted;
    if (_isMuted) {
      stop();
    }
  }

  // ── Public API ────────────────────────────────────────────────────────────

  /// Speaks [text] aloud via TTS, stopping any current speech first.
  /// Respects the mute/unmute setting.
  Future<void> speak(String text) async {
    if (_isMuted) return;
    await _speakNow(text, ++_playbackId);
  }

  Future<void> _speakNow(String text, int playbackId) async {
    await _ensureTtsInit();
    if (playbackId != _playbackId) return;
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (e) {
      AppLogger.error('KidSoundService: speak failed', e);
    }
  }

  // ── Phonetic Letter Pronunciations ───────────────────────────────────────
  // Native TTS engines on Android/iOS announce "Capital [Letter]" or "Small [Letter]"
  // when an isolated single character is passed. Using dictionary phonetic names
  // ensures the engine pronounces ONLY the clean character name ("A", "B", "C")
  // without any "Capital" or "Small" prefix on any device.
  static const Map<String, String> _phoneticLetterNames = {
    'A': 'a',
    'B': 'b',
    'C': 'c',
    'D': 'd',
    'E': 'e',
    'F': 'f',
    'G': 'g',
    'H': 'h',
    'I': 'i',
    'J': 'j',
    'K': 'k',
    'L': 'l',
    'M': 'm',
    'N': 'n',
    'O': 'o',
    'P': 'p',
    'Q': 'q',
    'R': 'r',
    'S': 's',
    'T': 't',
    'U': 'u',
    'V': 'v',
    'W': 'w',
    'X': 'x',
    'Y': 'y',
    'Z': 'z',
  };

  /// Returns the dictionary phonetic name for a letter (e.g. 'ay' for 'A'/'a').
  String getPhoneticLetterName(String letter) {
    final key = letter.trim().toUpperCase();
    return _phoneticLetterNames[key] ?? key;
  }

  /// Speaks a letter name aloud (e.g. 'A', 'B', 'C') without any prefix
  /// like 'Capital' or 'Small'.
  Future<void> speakLetter(String letter) async {
    final phonetic = getPhoneticLetterName(letter);
    await speak(phonetic);
  }

  /// Speaks the supporting phrase (e.g. "A for Apple") using pure letter
  /// pronunciation without any "Capital" or "Small" prefix.
  Future<void> speakLetterPhrase(String letter, String word) async {
    final phonetic = getPhoneticLetterName(letter);
    await speak('$phonetic for $word');
  }

  /// Plays the real animal sound for [animalId] (e.g. `'lion'`, `'dog'`).
  ///
  /// The audio file is expected at `assets/audio/animals/<animalId>.wav`.
  /// Falls back to TTS onomatopoeia if playback fails.
  Future<void> playAnimalSound(String animalId) async {
    if (_isMuted) return;
    await _playAnimalClip(animalId, ++_playbackId);
  }

  /// Plays the sound for [animalId], then says [name] (e.g. "Cat").
  /// The name is skipped if anything else plays, or the sound is stopped or
  /// muted, before it is reached.
  Future<void> playAnimalSoundThenName(String animalId, String name) async {
    if (_isMuted) return;
    final playbackId = ++_playbackId;
    await _playAnimalClip(animalId, playbackId);
    if (playbackId != _playbackId) return;
    await Future<void>.delayed(_nameDelay);
    if (playbackId != _playbackId) return;
    await _speakNow(name, playbackId);
  }

  Future<void> _playAnimalClip(String animalId, int playbackId) async {
    final id = animalId.toLowerCase();
    final assetPath = '${CommonKeys.assetsAudio}animals/$id.wav';
    debugPrint('KidSoundService: playAnimalSound for "$id" at "$assetPath"');
    try {
      await _tts.stop(); // Silence any ongoing TTS
      await _player.stop();
      if (playbackId != _playbackId) return;
      await _player.setAsset(assetPath);
      if (playbackId != _playbackId) return;
      await _player.seek(Duration.zero);
      await _player.play();
    } catch (e) {
      // Being replaced by a newer sound also lands here; that is not a failure
      if (playbackId != _playbackId) return;
      AppLogger.error(
        'KidSoundService: playAnimalSound failed for "$id", falling back to TTS',
        e,
      );
      // Graceful fallback: speak the onomatopoeia
      final fallback = _animalOnomatopoeia[id] ?? id;
      await _speakNow(fallback, playbackId);
    }
  }

  /// Plays the celebratory clapping sound.
  Future<void> playClappingSound() async {
    if (_isMuted) return;
    _playbackId++;
    try {
      await _clappingPlayer.stop();
      await _clappingPlayer.setAsset(CommonKeys.assetClappingSound);
      await _clappingPlayer.seek(Duration.zero);
      await _clappingPlayer.play();
    } catch (e) {
      AppLogger.error('KidSoundService: playClappingSound failed', e);
    }
  }

  /// Plays the selected character's sound and the clapping sound simultaneously.
  /// Runs both audio players concurrently so neither delays or interrupts the other.
  Future<void> playCelebrationSounds(String animalId) async {
    if (_isMuted) return;
    final playbackId = ++_playbackId;
    final id = animalId.toLowerCase();
    final animalAssetPath = '${CommonKeys.assetsAudio}animals/$id.wav';

    try {
      try {
        await _tts.stop();
      } catch (_) {}

      try {
        await Future.wait([
          _player.stop(),
          _clappingPlayer.stop(),
        ]);
      } catch (_) {}

      // Play animal sound
      final playAnimal = () async {
        try {
          await _player.setAsset(animalAssetPath);
          await _player.seek(Duration.zero);
          await _player.play();
        } catch (e) {
          AppLogger.error(
            'KidSoundService: celebration animal sound failed for "$id", falling back to TTS',
            e,
          );
          final fallback = _animalOnomatopoeia[id] ?? id;
          await _speakNow(fallback, playbackId);
        }
      }();

      // Play clapping sound
      final playClap = () async {
        try {
          await _clappingPlayer.setAsset(CommonKeys.assetClappingSound);
          await _clappingPlayer.seek(Duration.zero);
          await _clappingPlayer.play();
        } catch (e) {
          AppLogger.error(
            'KidSoundService: celebration clapping sound failed',
            e,
          );
        }
      }();

      await Future.wait([playAnimal, playClap]);
    } catch (e) {
      AppLogger.error('KidSoundService: playCelebrationSounds unexpected error', e);
    }
  }

  /// Stops any currently playing TTS or audio.
  Future<void> stop() async {
    _playbackId++;
    try {
      await _tts.stop();
      await _player.stop();
      await _clappingPlayer.stop();
    } catch (e) {
      AppLogger.error('KidSoundService: stop failed', e);
    }
  }

  /// Disposes audio players. Call when the app is shutting down.
  Future<void> dispose() async {
    try {
      await _player.dispose();
      await _clappingPlayer.dispose();
    } catch (e) {
      AppLogger.error('KidSoundService: dispose failed', e);
    }
  }
}
