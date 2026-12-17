import ctypes as c, os, sys, socket, errno
lib=c.CDLL("libseccomp.so.2")
lib.seccomp_init.restype=c.c_void_p
lib.seccomp_rule_add.argtypes=[c.c_void_p,c.c_uint32,c.c_int,c.c_uint32]
lib.seccomp_load.argtypes=[c.c_void_p]
ctx=lib.seccomp_init(0x7fff0000)
for name in [b'socket',b'connect',b'sendto',b'sendmsg',b'sendmmsg',b'bind',b'listen',b'accept',b'accept4']:
 nr=lib.seccomp_syscall_resolve_name(name)
 if nr>=0 and lib.seccomp_rule_add(ctx,0x00050000|errno.EPERM,nr,0)!=0:raise RuntimeError(name)
if lib.seccomp_load(ctx)!=0:raise RuntimeError('could not restrict network')
try: socket.socket()
except PermissionError: print('Verified network restriction: socket creation denied. Child processes inherit filter.',flush=True)
else:raise RuntimeError('network not blocked')
os.execvp(sys.argv[1],sys.argv[1:])
