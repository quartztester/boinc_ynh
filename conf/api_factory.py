# Wrapper around upstream boinc_api: seeds the in-memory client registry from
# EnvironmentFile vars so the dashboard survives API restarts, and bridges the
# legacy boinc_client library to BOINC >= 7.17 GUI RPC (HTTP framing).
import base64
import http.client
import os
import re
import uuid

import boinc_api.blueprints.v1.clients as _clients_module
from boinc_api.app import create_app as _upstream_create_app
from boinc_api.blueprints.v1.clients import _create_client
from boinc_client.clients.rpc_client import RpcClient as _LegacyRpcClient


class HttpRpcClient(_LegacyRpcClient):
    def create_connection(self):
        return None

    def authenticate(self) -> bool:
        return bool(self.password)

    def _call(self, req_string):
        conn = http.client.HTTPConnection(
            self.hostname, self.port, timeout=self.timeout
        )
        # the daemon's parser rejects self-closing tags: <op/> -> <op></op>
        req_string = re.sub(r"<(\w+)/>", r"<\1></\1>", req_string)
        body = f"<boinc_gui_rpc_request>\n{req_string}\n</boinc_gui_rpc_request>"
        token = base64.b64encode(f":{self.password}".encode()).decode()
        conn.request(
            "POST", "/boincrpc/1", body=body,
            headers={
                "Content-Type": "text/xml; charset=utf-8",
                "Authorization": f"Basic {token}",
            },
        )
        resp = conn.getresponse()
        data = resp.read().decode(errors="replace")
        conn.close()
        if resp.status != 200:
            raise RuntimeError(f"BOINC GUI RPC returned HTTP {resp.status}")
        # the HTTP body carries an <?xml?> prolog that lxml refuses in str form
        data = re.sub(r"<\?xml[^>]*\?>\s*", "", data)
        # schema drift: boinc_client 1.x predates BOINC 7.17+ host_info
        data = re.sub(r"<coprocs>.*?</coprocs>", "<coprocs></coprocs>", data, flags=re.S)
        for tag in ("platform_name", "have_cuda", "have_gpu", "have_apple_gpu"):
            data = re.sub(rf"<{tag}(?:\s*/>|>.*?</{tag}>)\n?", "", data, flags=re.S)
        # duplicate <platform> entries parse to a list; the model wants one string
        seen = []
        data = re.sub(
            r"<platform>.*?</platform>\s*",
            lambda m: m.group(0) if not seen and seen.append(1) is None else "",
            data,
        )
        return data.replace("\003", "")


_clients_module.RpcClient = HttpRpcClient


def create_app():
    app = _upstream_create_app()

    host = os.environ.get("BOINC_DEFAULT_RPC_HOST")
    if not host:
        return app

    client_params = {
        "name": os.environ.get("BOINC_DEFAULT_NAME", "this server"),
        "hostname": host,
        "port": int(os.environ.get("BOINC_DEFAULT_RPC_PORT", "31416")),
        "password": os.environ.get("BOINC_DEFAULT_RPC_PASSWORD", ""),
    }
    try:
        instance = _create_client(client_params)
    except Exception:
        import traceback

        traceback.print_exc()
        return app

    client_data = dict(client_params)
    client_data["instance"] = instance
    app.config["clients"][str(uuid.uuid4())] = client_data
    return app
