"""Puts finished pieces into the game: python3 tools/audio/to_game.py <folder with .wav> (made by pieces.py and notation.py).
Evens the loudness, keeps the layers of one piece in step, writes slice/assets/music/*.ogg."""
import sys, os, re, subprocess
SRC = sys.argv[1]; DST = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../slice/assets/music'); os.makedirs(DST, exist_ok=True)
# file in the game: (wav, loudness in LUFS, the wav whose loudness counts)
SET = {'battle_fight': ('battle_fight', -16, 'battle'), 'battle_boss': ('battle_boss', -16, 'battle'), 'war_fight': ('war_fight', -16, 'war'), 'war_boss': ('war_boss', -16, 'war'), 'wild_fight': ('wild_fight', -16, 'wild'), 'wild_boss': ('wild_boss', -16, 'wild'), 'wild_near': ('wild_near', -21, 0), 'garden': ('garden', -20, 0), 'cave': ('cave', -23, 0), 'tabla': ('tabla', -17, 0), 'near': ('near', -20, 0),
       'foot_0': ('foot_0', -15, 'foot'), 'foot_1': ('foot_1', -15, 'foot'), 'foot_2': ('foot_2', -15, 'foot'), 'foot_3': ('foot_3', -15, 'foot'), 'foot_end': ('foot_end', -16, 0),
       'jungle': ('jungle', -19, 0), 'beach': ('beach', -19, 0), 'angada': ('angada', -18, 0), 'rest': ('rest', -21, 0), 'rama': ('rama', -22, 0), 'grief': ('grief', -20, 0), 'ravana': ('ravana', -19, 0), 'om': ('om', -20, 0)}
def loud(p, stereo_gain=''):
    e = subprocess.run(['ffmpeg', '-nostats', '-hide_banner', '-i', p, '-af', 'ebur128', '-f', 'null', '-'], capture_output=True, text=True, stdin=subprocess.DEVNULL).stderr
    return float(re.findall(r'I:\s+(-?[\d.]+) LUFS', e)[-1])
for name, (wav, lufs, by) in SET.items():
    p = f'{SRC}/{wav}.wav'
    if not os.path.exists(p): continue
    g = lufs - loud(f'{SRC}/{by or wav}.wav')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', p, '-af', f'volume={g}dB,alimiter=limit=0.9:level=false:latency=true', '-c:a', 'libvorbis', '-q:a', '4', '-map_metadata', '-1', f'{DST}/{name}.ogg'], check=True, stdin=subprocess.DEVNULL)
    print(name, f'{g:+.1f} dB', os.path.getsize(f'{DST}/{name}.ogg') // 1024, 'KB')
