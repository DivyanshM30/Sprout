import 'dart:math';
import 'dart:typed_data';

class SoundSynth {
  static Uint8List generateWavBytes(String soundName) {
    List<int> pcmData;
    int sampleRate = 22050;

    switch (soundName) {
      case 'owl':
        pcmData = _generateOwlHoot(sampleRate);
        break;
      case 'frog':
        pcmData = _generateFrogRibbit(sampleRate);
        break;
      case 'squirrel':
        pcmData = _generateSquirrelChirp(sampleRate);
        break;
      case 'success':
        pcmData = _generateSuccessChime(sampleRate);
        break;
      case 'sunset':
        pcmData = _generateSunsetLullaby(sampleRate);
        break;
      default:
        pcmData = _generateOwlHoot(sampleRate);
    }

    final wavBytes = _createWavContainer(pcmData, sampleRate);
    return Uint8List.fromList(wavBytes);
  }

  static List<int> _createWavContainer(List<int> pcmData, int sampleRate) {
    final fileLength = 44 + pcmData.length;
    final header = List<int>.filled(44, 0);

    // RIFF header
    header[0] = 0x52; // R
    header[1] = 0x49; // I
    header[2] = 0x46; // F
    header[3] = 0x46; // F

    // File size - 8
    final size = fileLength - 8;
    header[4] = size & 0xFF;
    header[5] = (size >> 8) & 0xFF;
    header[6] = (size >> 16) & 0xFF;
    header[7] = (size >> 24) & 0xFF;

    // WAVE
    header[8] = 0x57;  // W
    header[9] = 0x41;  // A
    header[10] = 0x56; // V
    header[11] = 0x45; // E

    // fmt chunk
    header[12] = 0x66; // f
    header[13] = 0x6d; // m
    header[14] = 0x74; // t
    header[15] = 0x20; // ' '

    // Chunk size (16)
    header[16] = 16;
    header[17] = 0;
    header[18] = 0;
    header[19] = 0;

    // Audio format (1 = PCM)
    header[20] = 1;
    header[21] = 0;

    // Channels (1 = Mono)
    header[22] = 1;
    header[23] = 0;

    // Sample rate
    header[24] = sampleRate & 0xFF;
    header[25] = (sampleRate >> 8) & 0xFF;
    header[26] = (sampleRate >> 16) & 0xFF;
    header[27] = (sampleRate >> 24) & 0xFF;

    // Byte rate (sampleRate * channels * bits/8)
    final byteRate = sampleRate;
    header[28] = byteRate & 0xFF;
    header[29] = (byteRate >> 8) & 0xFF;
    header[30] = (byteRate >> 16) & 0xFF;
    header[31] = (byteRate >> 24) & 0xFF;

    // Block align (channels * bits/8 = 1)
    header[32] = 1;
    header[33] = 0;

    // Bits per sample (8)
    header[34] = 8;
    header[35] = 0;

    // data chunk
    header[36] = 0x64; // d
    header[37] = 0x61; // a
    header[38] = 0x74; // t
    header[39] = 0x61; // a

    // Data chunk size
    final dataSize = pcmData.length;
    header[40] = dataSize & 0xFF;
    header[41] = (dataSize >> 8) & 0xFF;
    header[42] = (dataSize >> 16) & 0xFF;
    header[43] = (dataSize >> 24) & 0xFF;

    return [...header, ...pcmData];
  }

  // Generate a double "hoo-hoo" sound (Low frequency sine wave with envelope)
  static List<int> _generateOwlHoot(int sampleRate) {
    final pcm = <int>[];
    final duration = 0.8; // seconds
    final numSamples = (sampleRate * duration).toInt();
    
    for (int i = 0; i < numSamples; i++) {
      double t = i / sampleRate;
      double freq = 220;
      
      double amplitude = 0.0;
      if (t < 0.3) {
        amplitude = sin(pi * t / 0.3);
      } else if (t > 0.4 && t < 0.7) {
        amplitude = sin(pi * (t - 0.4) / 0.3);
      }

      double val = sin(2 * pi * freq * t + 0.5 * sin(2 * pi * 8 * t));
      int sample = (128 + (val * amplitude * 60)).toInt();
      pcm.add(sample.clamp(0, 255));
    }
    return pcm;
  }

  // Generate a low buzzy frog ribbit
  static List<int> _generateFrogRibbit(int sampleRate) {
    final pcm = <int>[];
    final duration = 0.6;
    final numSamples = (sampleRate * duration).toInt();

    for (int i = 0; i < numSamples; i++) {
      double t = i / sampleRate;
      double freq = 85.0;
      double sawtooth = (t * freq) - (t * freq).floor();
      double val = 2.0 * sawtooth - 1.0;
      double tremolo = 0.5 + 0.5 * sin(2 * pi * 25 * t);
      
      double env = 0.0;
      if (t < 0.1) {
        env = t / 0.1;
      } else if (t > 0.1 && t < 0.5) {
        env = 1.0 - (t - 0.1) / 0.4;
      }

      int sample = (128 + (val * tremolo * env * 50)).toInt();
      pcm.add(sample.clamp(0, 255));
    }
    return pcm;
  }

  // Generate a high pitch chirp
  static List<int> _generateSquirrelChirp(int sampleRate) {
    final pcm = <int>[];
    final duration = 0.3;
    final numSamples = (sampleRate * duration).toInt();

    for (int i = 0; i < numSamples; i++) {
      double t = i / sampleRate;
      double freq = 1500 + 2000 * (t / duration);
      double val = sin(2 * pi * freq * t);
      double env = sin(pi * t / duration);

      int sample = (128 + (val * env * 70)).toInt();
      pcm.add(sample.clamp(0, 255));
    }
    return pcm;
  }

  // Generate a celebratory happy success chime (arpeggio C-E-G-C)
  static List<int> _generateSuccessChime(int sampleRate) {
    final pcm = <int>[];
    final duration = 1.2;
    final numSamples = (sampleRate * duration).toInt();
    final notes = [523.25, 659.25, 783.99, 1046.50];

    for (int i = 0; i < numSamples; i++) {
      double t = i / sampleRate;
      double val = 0.0;

      for (int noteIdx = 0; noteIdx < notes.length; noteIdx++) {
        double noteDelay = noteIdx * 0.15;
        if (t >= noteDelay) {
          double noteTime = t - noteDelay;
          double freq = notes[noteIdx];
          double decay = exp(-4.0 * noteTime);
          val += sin(2 * pi * freq * noteTime) * decay;
        }
      }

      int sample = (128 + (val * 40)).toInt();
      pcm.add(sample.clamp(0, 255));
    }
    return pcm;
  }

  // Generate a soft sunset lullaby chord
  static List<int> _generateSunsetLullaby(int sampleRate) {
    final pcm = <int>[];
    final duration = 2.0;
    final numSamples = (sampleRate * duration).toInt();
    final freqs = [261.63, 329.63, 392.00, 493.88];

    for (int i = 0; i < numSamples; i++) {
      double t = i / sampleRate;
      double val = 0.0;

      for (int j = 0; j < freqs.length; j++) {
        val += sin(2 * pi * freqs[j] * t);
      }

      double env = sin(pi * t / duration);
      int sample = (128 + (val * 15 * env)).toInt();
      pcm.add(sample.clamp(0, 255));
    }
    return pcm;
  }
}
