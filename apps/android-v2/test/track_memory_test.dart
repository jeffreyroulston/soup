import 'package:flutter_test/flutter_test.dart';
import 'package:soup_v2/src/data/models.dart';
import 'package:soup_v2/src/data/playback_prefs.dart';
import 'package:soup_v2/src/features/playback/playback_logic.dart';

MediaStreamInfo _audio(int i, String lang, String title, {bool def = false}) =>
    MediaStreamInfo(
      index: i,
      kind: StreamKind.audio,
      language: lang,
      displayTitle: title,
      isDefault: def,
    );

MediaStreamInfo _sub(int i, String lang, String title) => MediaStreamInfo(
  index: i,
  kind: StreamKind.subtitle,
  language: lang,
  displayTitle: title,
  isTextSubtitle: true,
);

CatalogItem _episode(String id, List<MediaStreamInfo> streams) => CatalogItem(
  id: id,
  name: id,
  type: 'Episode',
  seriesId: 'show',
  mediaStreams: streams,
);

void main() {
  final ep1 = _episode('e1', [
    _audio(1, 'jpn', 'Japanese', def: true),
    _audio(2, 'eng', 'English'),
    _sub(3, 'eng', 'English Forced'),
    _sub(4, 'eng', 'English Full'),
  ]);
  // Same tracks, different order and indexes.
  final ep2 = _episode('e2', [
    _audio(1, 'eng', 'English', def: true),
    _audio(2, 'jpn', 'Japanese'),
    _sub(5, 'eng', 'English Full'),
    _sub(6, 'eng', 'English Forced'),
  ]);
  final dubOnly = _episode('e3', [_audio(1, 'fra', 'French', def: true)]);

  test('a remembered pick carries to other episodes by language and title', () {
    final audio = RememberedTrack.of(ep1, ep1.mediaStreams[0]);
    final sub = RememberedTrack.of(ep1, ep1.mediaStreams[3]);
    expect(rememberedStreamIndex(ep1, StreamKind.audio, audio), 1);
    expect(rememberedStreamIndex(ep2, StreamKind.audio, audio), 2);
    expect(rememberedStreamIndex(ep2, StreamKind.subtitle, sub), 5);
    // Nothing in that language: the language settings decide.
    expect(rememberedStreamIndex(dubOnly, StreamKind.audio, audio), isNull);
  });

  test('subtitles turned off stay off', () {
    final off = RememberedTrack.of(ep1, null);
    expect(rememberedStreamIndex(ep2, StreamKind.subtitle, off), -1);
    expect(rememberedStreamIndex(ep2, StreamKind.subtitle, null), isNull);
  });

  test(
    'prefs remember per show and per user, and survive a round trip',
    () async {
      final prefs = PlaybackPrefs()..userId = 'u1';
      await prefs.rememberTrack(ep1, StreamKind.audio, ep1.mediaStreams[0]);
      await prefs.rememberTrack(ep1, StreamKind.subtitle, null);
      expect(prefs.rememberedTrack(ep2, StreamKind.audio)?.title, 'Japanese');
      expect(prefs.rememberedTrack(ep2, StreamKind.subtitle)?.index, -1);
      prefs.userId = 'u2';
      expect(prefs.rememberedTrack(ep2, StreamKind.audio), isNull);

      final decoded = TrackMemory.decodeAll(
        TrackMemory.encodeAll({
          'u1:show': TrackMemory(
            audio: RememberedTrack.of(ep1, ep1.mediaStreams[0]),
          ),
        }),
      );
      expect(decoded['u1:show']?.audio?.language, 'jpn');
      expect(decoded['u1:show']?.subtitle, isNull);
      expect(TrackMemory.decodeAll('not json'), isEmpty);
    },
  );
}
