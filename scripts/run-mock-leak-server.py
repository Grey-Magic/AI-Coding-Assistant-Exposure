#!/usr/bin/env python3
import http.server, socketserver, os
ROOT = "/tmp/opencode/web"
os.chdir(ROOT)


class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a):
        return


class TS(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


if __name__ == "__main__":
    with TS(("127.0.0.1", 18099), H) as s:
        s.serve_forever()