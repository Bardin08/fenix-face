"""Copy bin/fenix-face.prg to the watch over MTP, through the library inside OpenMTP.app.

Quit OpenMTP first. The watch leaves MTP mode when a session ends, so replug the cable before each run.
shortcut: stops if the face is already on the watch; add replacing when the first update ships.
"""
import json, os
from mtp import call
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'bin', 'fenix-face.prg'); DST = '/GARMIN/Apps'
r = call('Initialize')
if r.get('error'): raise SystemExit(f'init: {r}')
try:
    sid = call('FetchStorages')['data'][0]['Sid']
    ls = lambda: [(x['name'], x['size']) for x in call('Walk', dict(storageId=sid, fullPath=DST, recursive=False, skipDisallowedFiles=False, skipHiddenFiles=False))['data']]
    if any(n == 'fenix-face.prg' for n, _ in ls()): raise SystemExit('already there')
    print('upload', json.dumps(call('UploadFiles', dict(storageId=sid, sources=[SRC], destination=DST, preprocessFiles=True), extra=2))[:400])
    print('local size', os.path.getsize(SRC)); print('watch', ls())
finally:
    print('dispose', call('Dispose').get('error'))
