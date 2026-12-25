from http.server import BaseHTTPRequestHandler, HTTPServer
import os, sys, time

OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'studio')
os.makedirs(OUT_DIR, exist_ok=True)

class H(BaseHTTPRequestHandler):
    def do_POST(self):
        n = int(self.headers.get('Content-Length', '0'))
        body = self.rfile.read(n)
        name = self.path.strip('/').replace('/', '_') or 'dump'
        if not name.replace('.', '').replace('-', '').replace('_', '').isalnum():
            name = 'dump'
        path = os.path.join(OUT_DIR, name)
        if not path.endswith('.json') and not path.endswith('.txt'):
            path += '.txt'
        with open(path, 'wb') as f:
            f.write(body)
        print("POST", self.path, len(body), "->", path, flush=True)
        self.send_response(200)
        self.send_header('Content-Type', 'text/plain')
        self.end_headers()
        self.wfile.write(b'OK ' + str(len(body)).encode())

    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b'bubble bridge alive')

    def log_message(self, fmt, *args):
        pass

if __name__ == '__main__':
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8123
    print("listening on 127.0.0.1:%d" % port, flush=True)
    HTTPServer(('127.0.0.1', port), H).serve_forever()
