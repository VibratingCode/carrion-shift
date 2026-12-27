"""Serves the bake page on localhost and stores what it posts into raw/."""
import http.server,os,re,sys
os.chdir(os.path.dirname(os.path.abspath(__file__)))
class H(http.server.SimpleHTTPRequestHandler):
    def do_POST(s):
        n=os.path.basename(s.path)
        ok=re.fullmatch(r"[a-z_0-9]+\.(bin|tex|json)",n)
        d=s.rfile.read(int(s.headers["Content-Length"]))
        if ok: open("raw/"+n,"wb").write(d)
        s.send_response(200 if ok else 400);s.end_headers()
    def end_headers(s): s.send_header("Cache-Control","no-store");super().end_headers()
    def log_message(s,*a): pass
http.server.ThreadingHTTPServer(("127.0.0.1",int(sys.argv[1]) if len(sys.argv)>1 else 8765),H).serve_forever()
