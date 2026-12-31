"""Copy bin/fenix-face.prg to the watch over MTP, through the library inside OpenMTP.app.

Replaces an earlier copy and touches no other file. Quit OpenMTP first. The watch leaves MTP mode
when a session ends, so replug the cable before each run.
"""
import filecmp
import os
import tempfile

from mtp import call

NAME = 'fenix-face.prg'
SOURCE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'bin', NAME)
APPS = '/GARMIN/Apps'


def checked(name, arg=None, extra=0):
    reply = call(name, arg, extra)
    if reply.get('error'):
        raise SystemExit(f'{name}: {reply["error"]}')
    return reply['data']


checked('Initialize')
try:
    storage = checked('FetchStorages')[0]['Sid']
    checked('UploadFiles', dict(storageId=storage, sources=[SOURCE], destination=APPS, preprocessFiles=True), extra=2)
    listing = checked('Walk', dict(storageId=storage, fullPath=APPS, recursive=False,
                                   skipDisallowedFiles=False, skipHiddenFiles=False))
    names = [entry['name'] for entry in listing]
    if names.count(NAME) != 1:
        raise SystemExit(f'expected one {NAME} on the watch, found: {names}')
    with tempfile.TemporaryDirectory() as folder:
        checked('DownloadFiles', dict(storageId=storage, sources=[f'{APPS}/{NAME}'], destination=folder,
                                      preprocessFiles=True), extra=2)
        if not filecmp.cmp(SOURCE, os.path.join(folder, NAME), shallow=False):
            raise SystemExit('the copy on the watch differs from the build')
    print('installed: the copy on the watch matches the build')
finally:
    call('Dispose')
