enum GameSound { button, coin, serviceComplete, catAngry, levelComplete }

/// Menyimpan kebijakan audio sampai aset suara ditambahkan pada tahap audio.
///
/// Pemanggilan tetap aman sekarang: status musik/suara diterapkan, sedangkan
/// playback mengembalikan `false` karena proyek belum memiliki aset audio.
class AudioService {
  bool musicEnabled = true;
  bool soundEffectEnabled = true;
  String? currentMusic;

  void configure({bool? musicEnabled, bool? soundEffectEnabled}) {
    if (musicEnabled != null) {
      this.musicEnabled = musicEnabled;
      if (!musicEnabled) {
        currentMusic = null;
      }
    }
    if (soundEffectEnabled != null) {
      this.soundEffectEnabled = soundEffectEnabled;
    }
  }

  bool playMenuMusic() => _selectMusic('menu');

  bool playGameplayMusic() => _selectMusic('gameplay');

  bool playSound(GameSound sound) => soundEffectEnabled && false;

  void stopMusic() {
    currentMusic = null;
  }

  bool _selectMusic(String track) {
    if (!musicEnabled) {
      currentMusic = null;
      return false;
    }
    currentMusic = track;
    return false;
  }
}
