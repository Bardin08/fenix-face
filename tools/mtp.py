import ctypes, json, sys, threading
L = ctypes.CDLL('/Applications/OpenMTP.app/Contents/Resources/bin/arm64/kalam.dylib')
CB = ctypes.CFUNCTYPE(None, ctypes.c_char_p)
def call(name, arg=None, extra=0):
    out, ev = [], threading.Event()
    done = CB(lambda s: (out.append(s), ev.set()) and None)
    prog = [CB(lambda s: None) for _ in range(extra)]
    f = getattr(L, name); f.restype = None
    a = ([ctypes.c_char_p(json.dumps(arg).encode())] if arg is not None else []) + prog + [done]
    f(*a); ev.wait(40)
    keep.append((done, prog))
    return json.loads(out[0]) if out else {'error': 'timeout'}
keep = []
