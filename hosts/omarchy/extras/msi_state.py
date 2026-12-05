import fcntl, glob, sys, time
dev = None
for u in glob.glob("/sys/class/hidraw/hidraw*/device/uevent"):
    if "00001462:00007C56" in open(u).read().upper(): dev = "/dev/" + u.split("/")[4]
b = bytearray(185); b[0] = 0x52
with open(dev, "rb+", buffering=0) as f:
    fcntl.ioctl(f, 0xC0004807 | (185 << 16), b, True)
print(time.strftime("%H:%M:%S"), dev, " ".join("%s=%d/%02X%02X%02X/f%02X" % (n, b[o], b[o+1], b[o+2], b[o+3], b[o+8]) for n, o in (("JRGB1",1),("JRB1",31),("JRB2",42),("ONB",74))), "save=%d" % b[184], " ".join(sys.argv[1:]))
