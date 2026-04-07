#!/usr/bin/env python3
"""Create minimal silent MP3 files for testing audio player functionality."""

import os
import struct

audio_dir = "assets/samples/audio"
os.makedirs(audio_dir, exist_ok=True)

def create_silent_mp3(filename, duration_seconds=30):
    """Create a minimal silent MP3 file for testing."""
    filepath = os.path.join(audio_dir, filename)

    # This is a minimal valid MP3 header for silent audio
    # It's a very short loop of silence that players can handle
    mp3_data = bytes([
        # ID3v2 header (optional metadata)
        0x49, 0x44, 0x33,  # ID3
        0x04, 0x00, 0x00, 0x00,  # Version 4.0
        0x00, 0x00, 0x00, 0x00,  # Flags (none)
        0x00, 0x00, 0x00, 0x10,  # Size (16 bytes, placeholder)

        # Minimal MP3 frame (Layer III, 128kbps, 44100Hz, silent)
        0xFF, 0xFB, 0x90, 0x00,  # MPEG header
        # Silent frame data (576 samples of silence for Layer III)
    ] + [0x00] * 1000)  # Add some silent data

    with open(filepath, 'wb') as f:
        f.write(mp3_data)

    print(f"Created: {filepath}")
    return filepath

# Create sample audio files for chapters
chapter_names = [
    "atomic_habits_chapter_1.mp3",
    "atomic_habits_chapter_2.mp3",
    "atomic_habits_chapter_3.mp3",
    "atomic_habits_chapter_4.mp3",
    "atomic_habits_chapter_5.mp3",
    "deep_work_chapter_1.mp3",
    "deep_work_chapter_2.mp3",
    "psychology_of_money_chapter_1.mp3",
]

for filename in chapter_names:
    create_silent_mp3(filename)

print("\n✅ Sample audio files created successfully!")
print(f"Note: These are minimal silent MP3 files for testing the player UI and functionality.")
