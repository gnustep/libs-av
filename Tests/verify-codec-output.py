import json
import subprocess
import sys
from pathlib import Path

root = Path(sys.argv[1])
for filename in ('encoded.mp4', 'remuxed.mkv'):
    info = json.loads(subprocess.check_output([
        'ffprobe', '-v', 'error', '-count_frames', '-show_streams',
        '-of', 'json', str(root / filename)]))
    video = next(s for s in info['streams'] if s['codec_type'] == 'video')
    audio = next(s for s in info['streams'] if s['codec_type'] == 'audio')
    assert int(video['nb_read_frames']) == 10, info
    assert video['width'] == 64 and video['height'] == 48
    assert int(audio['sample_rate']) == 48000
    subprocess.check_call(['ffmpeg', '-v', 'error', '-xerror', '-i',
                           str(root / filename), '-f', 'null', '-'])
info = json.loads(subprocess.check_output([
    'ffprobe', '-v', 'error', '-show_packets', '-show_data', '-show_streams',
    '-of', 'json', str(root / 'metadata-0.ts')]))
assert info['streams'][0]['codec_name'] == 'timed_id3'
assert [float(p['pts_time']) for p in info['packets']] == [1.0, 2.0]

def syncsafe(data):
    assert all(b < 128 for b in data)
    return sum(b << (7 * (3 - i)) for i, b in enumerate(data))

for packet in info['packets']:
    data = b''.join(bytes.fromhex(line.split(':', 1)[1].split('  ')[0])
                    for line in packet['data'].splitlines() if ':' in line)
    assert data[:6] == b'ID3\x04\x00\x00'
    assert syncsafe(data[6:10]) == len(data) - 10
    frames = {}
    offset = 10
    while offset < len(data):
        name = data[offset:offset+4]
        length = syncsafe(data[offset+4:offset+8])
        assert data[offset+8:offset+10] == b'\0\0'
        frames[name] = data[offset+10:offset+10+length]
        offset += 10 + length
    assert offset == len(data)
    assert frames[b'TIT2'] == b'\x03' + 'Café'.encode()
    assert frames[b'PRIV'] == b'example.test\0\0\xff\x34\0'
assert not list(root.glob('.gsav-*')), 'Temporary output was not cleaned up'
print('Codec and timed-metadata round trips passed')
