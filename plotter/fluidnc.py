"""Talk to the plotter's FluidNC board over WiFi (used by the UI's Plotter panel).

- status / realtime keys (? ! ~ Ctrl-X): telnet, port 23, a short connection each time,
- commands ($H, $SD/Run=..., G0 Z5): the HTTP /command endpoint (same as the FluidNC WebUI, so an
  SD job keeps its output channel after we hang up),
- uploads: HTTP POST /upload, which writes to the SD card (overwrites a file of the same name).
"""
import re
import socket
import time
import urllib.parse
import urllib.request
import uuid

TIMEOUT = 5.0


class FluidNC:
    def __init__(self, host):
        host = (host or "").strip()
        if not re.fullmatch(r"[A-Za-z0-9.\-]+", host):
            raise ValueError(f"bad plotter address {host!r}")
        self.host = host

    # -- telnet: status and realtime keys
    def _telnet(self, data, until=None, wait=0.0):
        with socket.create_connection((self.host, 23), timeout=TIMEOUT) as s:
            s.sendall(data)
            out, end = b"", time.time() + (2.0 if until else wait)
            s.settimeout(0.1)
            while time.time() < end:
                try:
                    d = s.recv(4096)
                except socket.timeout:
                    continue
                if not d:
                    break
                out += d
                if until and until in out:
                    break
            return out.decode("utf-8", "replace")

    def status(self):
        """{'state': 'Idle', 'mpos': [x, y, z], 'sd': (percent, file) or None, 'raw': '<...>'}"""
        text = self._telnet(b"?", until=b">")
        m = re.search(r"<([^>]*)>", text)
        if not m:
            raise ConnectionError("no status from the plotter")
        fields = m.group(1).split("|")
        st = {"state": fields[0], "mpos": None, "sd": None, "raw": m.group(0)}
        for f in fields[1:]:
            k, _, v = f.partition(":")
            if k in ("MPos", "WPos"):
                st["mpos"] = [float(c) for c in v.split(",")]
            elif k == "SD":
                pct, _, name = v.partition(",")
                st["sd"] = (float(pct), name)
        return st

    def realtime(self, key):
        """'!' feed hold, '~' resume, 'reset' = Ctrl-X (stops a job at once; homing needed after)."""
        b = {"!": b"!", "~": b"~", "reset": b"\x18"}[key]
        self._telnet(b, wait=0.3)

    def line(self, line):
        """Send one command over telnet (for $H, $X, pen moves); raises on an immediate error."""
        text = self._telnet((line + "\n").encode(), wait=0.5)
        if re.search(r"error:\d+", text):
            raise RuntimeError(f"plotter answered {text.strip()!r} to {line!r}")
        return text

    # -- HTTP: commands and uploads
    def command(self, line, timeout=10.0):
        url = f"http://{self.host}/command?plain=" + urllib.parse.quote(line, safe="")
        with urllib.request.urlopen(url, timeout=timeout) as r:
            text = r.read().decode("utf-8", "replace")
        if re.search(r"error:\d+|ALARM", text):
            raise RuntimeError(f"plotter answered {text.strip()!r} to {line!r}")
        return text

    def upload(self, name, data, timeout=None):
        """Write `data` (bytes) to /sd/<name>. Default timeout: 30 s + 1 s per 20 kB (WiFi does ~100 kB/s)."""
        timeout = timeout or 30 + len(data) / 20000
        if not re.fullmatch(r"[A-Za-z0-9_.\-]+", name):
            raise ValueError(f"bad file name {name!r}")
        b = uuid.uuid4().hex
        body = (f"--{b}\r\nContent-Disposition: form-data; name=\"path\"\r\n\r\n/\r\n"
                f"--{b}\r\nContent-Disposition: form-data; name=\"{name}S\"\r\n\r\n{len(data)}\r\n"
                f"--{b}\r\nContent-Disposition: form-data; name=\"myfile[]\"; filename=\"{name}\"\r\n"
                f"Content-Type: application/octet-stream\r\n\r\n").encode() + data + f"\r\n--{b}--\r\n".encode()
        req = urllib.request.Request(f"http://{self.host}/upload?path=/", data=body, method="POST",
                                     headers={"Content-Type": f"multipart/form-data; boundary={b}"})
        with urllib.request.urlopen(req, timeout=timeout) as r:
            text = r.read().decode("utf-8", "replace")
        if f'"{name}"' not in text:
            raise RuntimeError(f"upload of {name} not confirmed by the plotter")
        return len(data)
