#!/usr/bin/env python3
# Hyper-V Cloud: free tunnel so the official Windows App can reach your PC (port 3389) through Pinggy.
# Free tunnels last about 60 minutes; this reconnects by itself and updates your app and MY-PC.md.
import os, re, select, socket, threading, time, urllib.request, json
import paramiko

LOCAL_PORT = 3389
def _local_ips():
    try:
        import subprocess
        ips = subprocess.run(["hostname", "-I"], capture_output=True, text=True, timeout=5).stdout.split()
    except Exception:
        ips = []
    return [i for i in ips if ":" not in i and not i.startswith("20.20.20.")]
TARGETS = _local_ips() + ["20.20.20.21", "127.0.0.1"]
PCID = os.environ.get("PCID", "")
PCID_AGENT = PCID
PASSWORD = os.environ.get("PASSWORD", "")
CS = os.environ.get("CS", "")
OWNER = os.environ.get("OWNER", "")
W = "https://win11-remote.mahrad610-m.workers.dev"


def log(*a):
    print(time.strftime("%H:%M:%S"), *a, flush=True)


def publish(addr):
    global PCID
    try:
        body = json.dumps({"addr": addr, "owner": OWNER, "pw": PASSWORD, "ak": PCID_AGENT}).encode()
        if CS:
            with urllib.request.urlopen(urllib.request.Request(f"{W}/cs/{CS}/addr", data=body, method="POST", headers={"User-Agent": "hvcloud", "content-type": "application/json"}), timeout=20) as r:
                PCID = r.read().decode().strip() or PCID
        elif PCID:
            urllib.request.urlopen(urllib.request.Request(f"{W}/u/{PCID}/addr", data=body, method="POST", headers={"User-Agent": "hvcloud", "content-type": "application/json"}), timeout=20).read()
        log("app updated")
    except Exception as e:
        log("app update failed:", e)
    app = f"{W}/u/{PCID}/go" if PCID else "(will appear after the next address update)"
    live = f"https://{CS}-8006.app.github.dev/" if CS else "(open the Ports tab, port 8006)"
    name = OWNER + "'s PC" if OWNER else "Your Hyper-V Cloud PC"
    text = (f"# {name}\n\n"
            f"Your own Hyper-V Direct Remote app: {app}\n"
            "(open it in Safari or Chrome, then Add to Home Screen)\n\n"
            f"Windows App address: {addr}\n\nUser name: User\n\nPassword: {PASSWORD}\n\n"
            f"Live screen: {live}\n\n"
            f"Updated {time.strftime('%Y-%m-%d %H:%M UTC', time.gmtime())}. The address changes about every 60 minutes; your app always has the newest one.\n"
            "Keep this password and your app link private.\n"
            "IMPORTANT: github.com/codespaces > ... > Keep codespace, so GitHub never deletes your PC.\n")
    try:
        open("/src/MY-PC.md", "w").write(text)
    except Exception as e:
        log("could not write MY-PC.md:", e)


def pump(chan):
    sock = None
    for host in TARGETS:
        try:
            sock = socket.create_connection((host, LOCAL_PORT), timeout=5)
            break
        except Exception as e:
            log("connect", host, "failed:", e)
    if sock is None:
        chan.close()
        return
    sock.settimeout(None)
    try:
        while True:
            r, _, _ = select.select([sock, chan], [], [], 60)
            if sock in r:
                d = sock.recv(65536)
                if not d:
                    break
                chan.sendall(d)
            if chan in r:
                d = chan.recv(65536)
                if not d:
                    break
                sock.sendall(d)
    except Exception:
        pass
    finally:
        sock.close()
        chan.close()


def run_once():
    t = paramiko.Transport(("free.pinggy.io", 443))
    t.set_keepalive(30)
    t.start_client(timeout=20)
    t.auth_password("tcp", "")
    t.request_port_forward("localhost", 0)
    sess = t.open_session()
    sess.exec_command("")
    buf, addr, start = "", None, time.time()
    while addr is None and time.time() - start < 30:
        if sess.recv_ready():
            buf += sess.recv(4096).decode(errors="ignore")
            m = re.search(r"tcp://([\w.-]+:\d+)", buf)
            if m:
                addr = m.group(1)
        time.sleep(0.3)
    if not addr:
        raise RuntimeError("no address from pinggy: " + buf[:200])
    log("ADDRESS:", addr)
    publish(addr)
    while t.is_active():
        chan = t.accept(5)
        if chan is not None:
            threading.Thread(target=pump, args=(chan,), daemon=True).start()
    log("tunnel closed, reconnecting")


while True:
    try:
        run_once()
    except Exception as e:
        log("error:", e)
    time.sleep(5)
