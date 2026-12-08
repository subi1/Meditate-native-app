#!/usr/bin/env python3
"""Simple HTTPS server for local PWA testing."""
import os, ssl, sys
from http.server import HTTPServer, SimpleHTTPRequestHandler
from pathlib import Path

CERT_FILE = Path('localhost.pem'); KEY_FILE = Path('localhost-key.pem')

def generate_cert():
    from subprocess import run
    try: run(['mkcert', '-install'], check=True, capture_output=True); run(['mkcert', 'localhost'], check=True, capture_output=True); print('✓ Certificate generated with mkcert'); return True
    except: pass
    try:
        import tempfile
        with tempfile.NamedTemporaryFile(mode='w', suffix='.cnf', delete=False) as f:
            f.write('''[req]\ndistinguished_name = req_distinguished_name\nx509_extensions = v3_req\nprompt = no\n[req_distinguished_name]\nCN = localhost\n[v3_req]\nsubjectAltName = @alt_names\n[alt_names]\nDNS.1 = localhost\nIP.1 = 127.0.0.1''')
            cnf = f.name
        run(['openssl', 'req', '-x509', '-newkey', 'rsa:2048', '-keyout', str(KEY_FILE), '-out', str(CERT_FILE), '-days', '365', '-nodes', '-config', cnf], check=True, capture_output=True)
        import os; os.unlink(cnf); print('✓ Certificate generated with openssl'); return True
    except Exception as e: print(f'✗ Failed to generate certificate: {e}'); return False

class NoCacheHandler(SimpleHTTPRequestHandler):
    def end_headers(self): self.send_header('Cache-Control', 'no-store, must-revalidate'); self.send_header('Service-Worker-Allowed', '/'); super().end_headers()
    def log_message(self, format, *args): print(f'{self.address_string()} - {format % args}')

def main():
    os.chdir(Path(__file__).parent)
    if not CERT_FILE.exists() or not KEY_FILE.exists():
        print('Generating SSL certificate...')
        if not generate_cert(): sys.exit(1)
    server = HTTPServer(('localhost', 3000), NoCacheHandler)
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER); context.load_cert_chain(CERT_FILE, KEY_FILE)
    server.socket = context.wrap_socket(server.socket, server_side=True)
    print('\n🚀 Meditate PWA Server'); print('━━━━━━━━━━━━━━━━━━━━━━━━━━━'); print('📱 Open https://localhost:3000 in Safari (iOS) or Chrome (Android)'); print('🔒 Accept the certificate warning (self-signed)'); print('➕ Tap Share → "Add to Home Screen" to install'); print('━━━━━━━━━━━━━━━━━━━━━━━━━━━\n')
    try: server.serve_forever()
    except KeyboardInterrupt: print('\n👋 Server stopped')

if __name__ == '__main__': main()