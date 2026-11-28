"""Substitui o ksystemstats por uma máquina fictícia, para testar casos extremos.

Os valores são INVENTADOS. Serve só para conferir o layout.
"""
import math, time
import dbus, dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

IFACE = "org.kde.ksystemstats1"
GiB = 1024 ** 3
# Unidades de KSysGuard::Unit e tipos de QVariant.
NONE, BYTE, BYTERATE, MHZ, CELSIUS, WATT, PERCENT = -1, 100, 200, 302, 1000, 700, 1002
STRING, DOUBLE = 10, 6
table = {}

def add(sid, value, unit=NONE, top=0):
    table[sid] = (value, unit, top)

def wave(base, amp, period):
    return lambda: max(0, base + amp * math.sin(time.time() / period))

for i in range(32):
    add(f"cpu/cpu{i}/usage", wave(10 + i * 2.7, 12, 2 + i % 5), PERCENT, 100)
    add(f"cpu/cpu{i}/frequency", 4200 + i * 10, MHZ)
    add(f"cpu/cpu{i}/temperature", 55 + i % 9, CELSIUS)
add("cpu/all/usage", wave(63, 15, 4), PERCENT, 100)
add("cpu/all/averageTemperature", 68, CELSIUS)
add("cpu/all/averageFrequency", 4350, MHZ)
add("cpu/loadaverages/loadaverage1", 12.4)
for key, v in dict(total=64, application=29, cache=21, buffer=2, free=33, used=31).items():
    add(f"memory/physical/{key}", v * GiB, BYTE, 64 * GiB)
add("memory/physical/usedPercent", wave(48, 3, 7), PERCENT, 100)
add("memory/swap/total", 8 * GiB, BYTE)
add("memory/swap/used", 1.2 * GiB, BYTE, 8 * GiB)
for i in range(4):
    add(f"lmsensors/spd5118-i2c-0-5{i}/temp1", 41 + i, CELSIUS)
add("gpu/all/usage", wave(82, 14, 3), PERCENT, 100)
for key, (v, u) in dict(usage=(wave(82, 14, 3), PERCENT), name=("GPU de demonstração", NONE),
        usedVram=(9.4 * GiB, BYTE), totalVram=(16 * GiB, BYTE), temperature=(74, CELSIUS),
        power=(212, WATT), coreFrequency=(2610, MHZ), memoryFrequency=(10500, MHZ)).items():
    add(f"gpu/gpu0/{key}", v, u, 100 if key == "usage" else 0)
for n, (dev, name, ip) in enumerate([("enp5s0", "Rede cabeada", "192.168.0.10"),
                                     ("wlan0", "Wi-Fi com um nome bem comprido 5 GHz", "192.168.0.23")]):
    add(f"network/{dev}/download", wave(9e6 / (n * 8 + 1), 7e6 / (n * 8 + 1), 3), BYTERATE)
    add(f"network/{dev}/upload", wave(2e6 / (n + 1), 1.5e6 / (n + 1), 5), BYTERATE)
    add(f"network/{dev}/network", name)
    add(f"network/{dev}/ipv4address", ip)
add("network/all/download", 1e7, BYTERATE)
for dev, name, size, pct in [("a", "Sistema", 1000, 41), ("b", "Jogos", 2000, 93), ("c", "Backup", 4000, 78)]:
    b = f"disk/{dev}/"
    add(b + "name", name)
    add(b + "total", size * 1e9, BYTE)
    add(b + "used", size * pct * 1e7, BYTE)
    add(b + "free", size * (100 - pct) * 1e7, BYTE)
    add(b + "usedPercent", pct, PERCENT, 100)
    add(b + "read", wave(3e8, 2e8, 2), BYTERATE)
    add(b + "write", wave(8e7, 6e7, 3), BYTERATE)
for key, v in dict(usedPercent=75).items():
    add(f"disk/all/{key}", v, PERCENT, 100)
add("disk/all/read", 9e8, BYTERATE)
add("disk/all/write", 2.4e8, BYTERATE)

def info(sid):
    value, unit, top = table[sid]
    kind = STRING if isinstance(value, str) else DOUBLE
    return dbus.Struct((sid.split("/")[-1], "", "", dbus.UInt32(kind), dbus.Int32(unit),
                        0.0, float(top)), signature="sssuidd")

def data(ids):
    out = []
    for sid in ids:
        if sid in table:
            v = table[sid][0]
            v = v() if callable(v) else v
            out.append(dbus.Struct((sid, v if isinstance(v, str) else dbus.Double(v)), signature="sv"))
    return dbus.Array(out, signature="(sv)")

class Daemon(dbus.service.Object):
    subscribed = set()

    @dbus.service.method(IFACE, out_signature="a{s(sssuidd)}")
    def allSensors(self):
        return {s: info(s) for s in table}

    @dbus.service.method(IFACE, in_signature="as", out_signature="a{s(sssuidd)}")
    def sensors(self, ids):
        return dbus.Dictionary({s: info(s) for s in ids if s in table}, signature="s(sssuidd)")

    @dbus.service.method(IFACE, in_signature="as", out_signature="a(sv)")
    def sensorData(self, ids):
        return data(ids)

    @dbus.service.method(IFACE, in_signature="as")
    def subscribe(self, ids):
        self.subscribed |= set(map(str, ids))

    @dbus.service.method(IFACE, in_signature="as")
    def unsubscribe(self, ids):
        self.subscribed -= set(map(str, ids))

    @dbus.service.signal(IFACE, signature="a(sv)")
    def newSensorData(self, values):
        pass

    def tick(self):
        self.newSensorData(data(self.subscribed))
        return True

DBusGMainLoop(set_as_default=True)
bus = dbus.SessionBus()
name = dbus.service.BusName(IFACE, bus)
daemon = Daemon(bus, "/org/kde/ksystemstats1")
GLib.timeout_add(500, daemon.tick)
GLib.MainLoop().run()
