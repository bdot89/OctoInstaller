# drives the script in a real terminal: python3 menu.py ROWSxCOLS keys... -- command...   (keys: names or text)
import os, pty, sys, time, select, struct, fcntl, termios, signal
i = sys.argv.index('--'); size, keys, cmd = sys.argv[1], sys.argv[2:i], sys.argv[i+1:]
K = dict(up='\x1b[A', down='\x1b[B', pgdn='\x1b[6~', end='\x1b[F', home='\x1b[H', space=' ', enter='\r', ctrlc='\x03')
r, c = map(int, size.split('x'))
pid, fd = pty.fork()
if pid == 0:
    os.environ['TERM'] = os.environ.get('MENUTERM', 'xterm-256color'); os.execvp(cmd[0], cmd)
fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', r, c, 0, 0))
buf = b''
def pump(quiet, limit):
    global buf; end = time.time() + limit; last = time.time()
    while time.time() < end and time.time() - last < quiet:
        if select.select([fd], [], [], 0.05)[0]:
            try: d = os.read(fd, 65536)
            except OSError: return False
            if not d: return False
            buf += d; last = time.time()
    return True
def screen():
    import re
    s = buf.decode('utf8', 'replace'); s = s[s.rfind('\x1b[H'):] if '\x1b[H' in s else s
    return re.sub(r'\x1b\[[0-9;?]*[A-Za-z]', '', s).replace('\r', '')
pump(1.5, 25)
for k in keys:
    if k == 'show': print('=== screen'); print(screen()); continue
    if k.startswith('wait:'): pump(float(k[5:]), 25); continue
    for ch in ([K[k]] if k in K else k): os.write(fd, ch.encode())
    pump(0.6, 25)
pump(8, 120)
sys.stdout.write('=== end\n' + screen()[-2500:])
try: p, st = os.waitpid(pid, os.WNOHANG); print('\nexit', os.waitstatus_to_exitcode(st) if p else 'STILL RUNNING')
except ChildProcessError: pass
