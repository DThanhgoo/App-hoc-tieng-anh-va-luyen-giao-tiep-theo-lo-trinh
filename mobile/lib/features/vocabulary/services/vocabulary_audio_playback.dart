import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart'
    show MissingPluginException, PlatformException, rootBundle;

abstract interface class VocabularyAudioPlayback {
  Stream<bool> get playbackChanges;

  Future<bool> play(String word);

  Future<bool> stop();

  Future<void> dispose();
}

class AudioplayersVocabularyAudioPlayback implements VocabularyAudioPlayback {
  final AudioPlayer _player;

  AudioplayersVocabularyAudioPlayback({AudioPlayer? player})
    : _player = player ?? AudioPlayer();

  @override
  Stream<bool> get playbackChanges =>
      _player.onPlayerStateChanged.map((state) => state == PlayerState.playing);

  @override
  Future<bool> play(String word) async {
    final slug = word
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    if (slug.isEmpty) return false;

    final path = 'vocabulary_audio/$slug.mp3';
    try {
      await rootBundle.load('assets/$path');
    } on FlutterError {
      return false;
    }

    try {
      await _player.play(AssetSource(path));
      return true;
    } on PlatformException {
      await _player.stop();
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<bool> stop() async {
    try {
      await _player.stop();
      return true;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return true;
    }
  }

  @override
  Future<void> dispose() async {
    try {
      await _player.dispose();
    } on MissingPluginException {
      return;
    }
  }
}
