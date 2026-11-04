# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.core import Chart as _engine_Chart
import http.client
import socket
import time
from urllib.parse import urlsplit




def test_early_size_refusal_allows_upload_to_finish_without_socket_reset():
    # A client may finish transmitting an ordinary oversize event after it
    # receives the early 413. Closing on unread bytes races its upload on Windows.
    with _engine_Chart({"series": []}).serve() as live:
        url = urlsplit(live.url)
        body = b"x" * (1024 * 1024 + 32)
        with socket.create_connection((url.hostname, url.port), timeout=3) as connection:
            headers = ("POST " + url.path + "event HTTP/1.1\r\nHost: " + url.netloc +
                       "\r\nContent-Type: application/json\r\nContent-Length: " + str(len(body)) + "\r\n\r\n")
            connection.sendall(headers.encode())
            response = http.client.HTTPResponse(connection)
            response.begin()
            assert response.status == 413
            for start in range(0, len(body), 65536):
                connection.sendall(body[start:start + 65536])
                time.sleep(.001)
            assert response.read() == b"{}"
        # The refused body must never reach callbacks; a normal request recovers.
        healthy = http.client.HTTPConnection(url.hostname, url.port, timeout=3)
        healthy.request("POST", url.path + "event", b'{"event":"click"}', {"Content-Type":"application/json"})
        assert healthy.getresponse().status == 200
        healthy.close()


def test_size_refusal_does_not_wait_indefinitely_for_missing_body():
    with _engine_Chart({"series": []}).serve() as live:
        url = urlsplit(live.url)
        with socket.create_connection((url.hostname, url.port), timeout=3) as connection:
            started = time.monotonic()
            connection.sendall(("POST " + url.path + "event HTTP/1.1\r\nHost: " + url.netloc +
                                "\r\nContent-Length: 1048577\r\n\r\n").encode())
            response = http.client.HTTPResponse(connection)
            response.begin()
            assert response.status == 413
            assert response.read() == b"{}"
            assert connection.recv(1) == b""
            assert time.monotonic() - started < 2.5
