import numpy as np
from scipy.io.wavfile import write
import random

def generate_tone(frequency, duration, sample_rate=44100, volume=0.5):
    t = np.linspace(0, duration, int(sample_rate * duration), False)
    tone = np.sin(frequency * t * 2 * np.pi)
    return tone * volume

def generate_munch():
    sample_rate = 44100
    duration = 0.1
    t = np.linspace(0, duration, int(sample_rate * duration), False)
    # A short, high-pitched crunch
    noise = np.random.normal(0, 1, int(sample_rate * duration))
    envelope = np.exp(-t * 20)
    audio = noise * envelope * 0.5
    
    # Scale to 16-bit integer
    audio = np.int16(audio * 32767)
    write("assets/audio/munch.wav", sample_rate, audio)

def generate_game_over():
    sample_rate = 44100
    duration = 0.5
    t = np.linspace(0, duration, int(sample_rate * duration), False)
    # Descending tones
    freqs = np.linspace(800, 200, len(t))
    audio = np.sin(freqs * t * 2 * np.pi) * 0.5 * np.exp(-t * 3)
    
    audio = np.int16(audio * 32767)
    write("assets/audio/game_over.wav", sample_rate, audio)

def generate_bgm():
    # Very simple lo-fi loop (simulated with random notes)
    sample_rate = 44100
    bpm = 90
    beat_duration = 60 / bpm
    total_beats = 16
    audio = np.array([])
    
    scale = [261.63, 293.66, 329.63, 349.23, 392.00, 440.00] # C major pentatonic-ish
    
    for _ in range(total_beats):
        freq = random.choice(scale)
        tone = generate_tone(freq, beat_duration, sample_rate, 0.3)
        # Apply envelope
        env_len = len(tone)
        env = np.linspace(1, 0, env_len)
        tone = tone * env
        audio = np.concatenate((audio, tone))
        
    audio = np.int16(audio * 32767)
    write("assets/audio/bgm.wav", sample_rate, audio)

if __name__ == "__main__":
    generate_munch()
    generate_game_over()
    generate_bgm()
