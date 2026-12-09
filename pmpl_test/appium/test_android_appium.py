"""Cafind Android UI through Appium's W3C endpoint and UiAutomator2."""
import base64
import os
from pathlib import Path
import subprocess
import time

import httpx
import pytest


PACKAGE = "com.cafind.cafind.pmpl"
CAFE = "Kafe PMPL Utara"
CAFE_ID = "00000000-0000-0000-0000-000000000001"
NETWORK_ERROR = "Gagal terhubung ke server"
ELEMENT = "element-6066-11e4-a52e-4f735466cecf"
API_PORT = "tcp:18092"
AUTH_PORT = "tcp:19119"
API = "http://127.0.0.1:18092"
SERVER = "http://127.0.0.1:14724"

CASES = {
    "test_guest": ("A-001", "Lewati onboarding, lalu pilih Jelajahi Tanpa Akun.", "Feed menampilkan Kafe PMPL Utara setelah masuk sebagai tamu."),
    "test_cafe_detail": ("A-002", "Buka kartu Kafe PMPL Utara dari Eksplorasi.", "Detail memuat nama kafe, alamat Malang, dan kontrol arah."),
    "test_semantic_search": ("A-003", "Masukkan Kafe PMPL Utara dari tab Pencarian.", "Kafe dari fixture muncul dengan label kecocokan nama."),
    "test_single_absa_filter": ("A-004", "Pilih wifi cepat pada tab ABSA Filter.", "Dua kafe fixture cocok dengan kriteria Wi-Fi."),
    "test_multiple_absa_filters": ("A-005", "Pilih wifi cepat dan harga murah.", "Utara cocok penuh dan Selatan cocok sebagian. Bukti harga ditampilkan."),
    "test_saved_cafe": ("A-006", "Simpan PMPL Utara dan buka Cafe Tersimpan dari Profil.", "Kartu PMPL Utara tampil di daftar tersimpan."),
    "test_map_refresh_and_marker_navigation": ("A-007", "Perbarui peta dan buka marker PMPL Utara.", "Peta menampilkan dua kafe. Marker membuka detail PMPL Utara."),
    "test_offline_and_retry": ("A-008", "Putuskan reverse API milik emulator, buka ulang aplikasi, lalu pulihkan reverse dan tekan Coba Lagi.", "Feed menampilkan galat saat terputus dan kembali memuat PMPL Utara sesudah koneksi pulih."),
}


class Android:
    def __init__(self, client, session, adb, serial, evidence):
        self.client = client
        self.session = session
        self.adb = adb
        self.serial = serial
        self.evidence = evidence

    def send(self, method, path, payload=None):
        response = self.client.request(method, f"/session/{self.session}{path}", json=payload)
        body = response.json()
        assert response.is_success, f"{method} {path}: {body.get('value')}"
        return body.get("value")

    def execute(self, command, **args):
        return self.send("POST", "/execute/sync", {"script": f"mobile: {command}", "args": [args]})

    def elements(self, using, value):
        return self.send("POST", "/elements", {"using": using, "value": value})

    def find(self, using, value, timeout=20):
        deadline = time.monotonic() + timeout
        while time.monotonic() < deadline:
            matches = self.elements(using, value)
            if matches:
                return matches[0][ELEMENT]
            time.sleep(0.35)
        pytest.fail(f"Android UI tidak menampilkan locator {using} {value!r}")

    def text(self, label, *, timeout=20):
        return self.find("xpath", f'//*[contains(@text, "{label}") or contains(@content-desc, "{label}")]', timeout)

    def tap(self, element):
        self.send("POST", f"/element/{element}/click", {})

    def id(self, label):
        return self.find("id", label)

    def tap_text(self, label):
        element = self.text(label)
        self.tap(element)

    def see_on_list(self, label, *, direction="down"):
        locator = f'//*[contains(@text, "{label}") or contains(@content-desc, "{label}")]'
        size = self.send("GET", "/window/rect")
        for _ in range(6):
            matches = self.elements("xpath", locator)
            if matches:
                return matches[0][ELEMENT]
            self.execute("scrollGesture", left=16, top=size["height"] // 3,
                         width=size["width"] - 32, height=size["height"] // 2,
                         direction=direction, percent=0.65)
            time.sleep(0.4)
        return self.text(label)

    def back(self):
        self.send("POST", "/back", {})

    def capture(self, name):
        pixels = base64.b64decode(self.send("GET", "/screenshot"))
        assert pixels.startswith(b"\x89PNG\r\n\x1a\n"), "Appium tidak mengirim screenshot PNG"
        self.evidence.joinpath(f"{name}.png").write_bytes(pixels)

    def adb_reverse(self, *parameters):
        subprocess.run([self.adb, "-s", self.serial, "reverse", *parameters],
                       check=True, timeout=10, capture_output=True, text=True)


def blocked(reason):
    pytest.skip(f"BLOCKED: {reason}")


@pytest.fixture(scope="module")
def android():
    serial = os.environ.get("CAFIND_APPIUM_DEVICE", "emulator-5650")
    local = Path(__file__).resolve().parents[2] / ".dart_tool" / "pmpl-appium"
    apk = Path(os.environ.get("CAFIND_APPIUM_APK", local / "cafind-appium.apk")).resolve()
    adb = os.environ.get("CAFIND_APPIUM_ADB", str(Path(os.environ["LOCALAPPDATA"]) / "Android/Sdk/platform-tools/adb.exe"))
    sdk = Path(adb).parents[1]
    tools = sorted(sdk.glob("build-tools/*/aapt.exe"))
    if not apk.is_file() or not tools or not Path(adb).is_file():
        blocked("APK PMPL, aapt, atau ADB belum tersedia.")
    identity = subprocess.run([str(tools[-1]), "dump", "badging", str(apk)], capture_output=True,
                              text=True, timeout=10)
    if identity.returncode != 0 or f"package: name='{PACKAGE}' " not in identity.stdout:
        blocked("Paket APK tidak terverifikasi sebagai com.cafind.cafind.pmpl.")
    device = subprocess.run([adb, "-s", serial, "emu", "avd", "name"], capture_output=True,
                            text=True, timeout=10)
    if device.returncode != 0 or "Cafind_PMPL" not in device.stdout.splitlines():
        blocked("Perangkat emulator Cafind_PMPL belum siap atau ID tidak cocok.")
    evidence = Path(os.environ.get("CAFIND_APPIUM_EVIDENCE", local / "evidence")).resolve()
    evidence.mkdir(parents=True, exist_ok=True)
    try:
        with httpx.Client(timeout=5) as probe:
            if probe.get(f"{API}/health").json().get("env") != "pmpl":
                blocked("Backend loopback belum terverifikasi sebagai fixture PMPL.")
            if not probe.get(f"{SERVER}/status").json().get("value", {}).get("ready"):
                blocked("Server Appium belum siap.")
            auth = probe.get("http://127.0.0.1:4419/emulators").json().get("auth", {})
            if auth.get("port") != 19119:
                blocked("Firebase Auth Emulator belum terdaftar pada port PMPL 19119.")
    except (httpx.HTTPError, ValueError) as error:
        blocked(f"Prasyarat loopback gagal: {error}")

    with httpx.Client(base_url=SERVER, timeout=150) as client:
        runner = Android(client, None, adb, serial, evidence)
        runner.adb_reverse(API_PORT, API_PORT)
        runner.adb_reverse(AUTH_PORT, AUTH_PORT)
        try:
            response = client.post("/session", json={"capabilities": {"alwaysMatch": {
                "platformName": "Android",
                "appium:automationName": "UiAutomator2",
                "appium:udid": serial,
                "appium:app": str(apk),
                "appium:appPackage": PACKAGE,
                "appium:appActivity": "com.cafind.cafind.MainActivity",
                "appium:enforceAppInstall": True,
                "appium:systemPort": 18220,
                "appium:uiautomator2ServerInstallTimeout": 65000,
            }}})
            if not response.is_success:
                blocked(f"Sesi UiAutomator2 gagal dibuat: {response.json().get('value', {}).get('message')}")
            runner.session = response.json()["value"]["sessionId"]
            runner.send("POST", "/appium/settings", {"settings": {
                "disableIdLocatorAutocompletion": True, "waitForIdleTimeout": 800,
            }})
            yield runner
        finally:
            if runner.session:
                runner.send("DELETE", "")
            runner.adb_reverse("--remove", API_PORT)
            runner.adb_reverse("--remove", AUTH_PORT)


@pytest.fixture
def proof(request, android):
    case_id, action, expected = CASES[request.node.name]
    print(f"{case_id} | Langkah: {action} | Expected: {expected}", flush=True)
    yield case_id
    try:
        android.capture(case_id)
    except (AssertionError, httpx.HTTPError) as error:
        print(f"{case_id} | Screenshot gagal: {error}", flush=True)
    android.evidence.joinpath(f"{case_id}.xml").write_text(android.send("GET", "/source"), encoding="utf-8")


def go_home(android):
    elements = android.elements("xpath", '//*[contains(@content-desc, "Eksplorasi") or @text="Eksplorasi"]')
    if not elements:
        android.back()
    android.tap_text("Eksplorasi")
    return android.text(CAFE)


def test_guest(android, proof):
    android.tap_text("Lewati")
    android.tap_text("Jelajahi Tanpa Akun")
    assert android.text(CAFE, timeout=35)
    android.tap_text("Profil")
    assert android.text("Tamu")
    android.tap_text("Eksplorasi")


def test_cafe_detail(android, proof):
    android.tap(go_home(android))
    assert android.text(CAFE)
    assert android.text("Malang")
    assert android.see_on_list("Arahkan di Google Maps")
    android.back()


def test_semantic_search(android, proof):
    android.tap_text("Pencarian")
    field = android.id("semantic-query")
    android.tap(field)
    editable = android.find("class name", "android.widget.EditText")
    android.send("POST", f"/element/{editable}/value", {"text": CAFE})
    android.execute("performEditorAction", action="search")
    assert android.text(CAFE)
    assert android.text("Nama kafe cocok")


def test_single_absa_filter(android, proof):
    android.tap_text("Pencarian")
    android.tap_text("ABSA Filter")
    android.tap_text("wifi cepat")
    assert android.see_on_list("Kafe PMPL Selatan")
    assert android.find("xpath", '//*[contains(@content-desc, "Kafe PMPL Selatan") and contains(@content-desc, "Cocok semua kriteria")]')
    assert android.see_on_list("Kafe PMPL Utara", direction="up")
    assert android.find("xpath", '//*[contains(@content-desc, "Kafe PMPL Utara") and contains(@content-desc, "Cocok semua kriteria")]')


def test_multiple_absa_filters(android, proof):
    android.tap(android.see_on_list("harga murah", direction="up"))
    assert android.see_on_list("Cocok sebagian")
    assert android.find("xpath", '//*[contains(@content-desc, "Kafe PMPL Selatan") and contains(@content-desc, "Cocok sebagian")]')
    assert android.see_on_list("Cocok semua kriteria", direction="up")
    assert android.find("xpath", '//*[contains(@content-desc, "Kafe PMPL Utara") and contains(@content-desc, "Cocok semua kriteria") and contains(@content-desc, "harga murah ·")]')


def test_saved_cafe(android, proof):
    go_home(android)
    android.tap(android.id(f"bookmark-{CAFE_ID}"))
    android.tap_text("Profil")
    android.tap_text("Cafe Tersimpan")
    assert android.text(CAFE)
    android.back()


def test_map_refresh_and_marker_navigation(android, proof):
    android.tap_text("Peta")
    android.tap(android.id("map-refresh"))
    assert android.text("2 Kafe")
    android.tap(android.id(f"map-marker-{CAFE_ID}"))
    assert android.text(CAFE)
    assert android.see_on_list("Arahkan di Google Maps")
    android.back()


def test_offline_and_retry(android, proof):
    android.adb_reverse("--remove", API_PORT)
    try:
        android.execute("terminateApp", appId=PACKAGE)
        android.execute("activateApp", appId=PACKAGE)
        assert android.text(NETWORK_ERROR, timeout=35)
        assert android.see_on_list("Coba Lagi")
        android.capture(f"{proof}-offline")
    finally:
        android.adb_reverse(API_PORT, API_PORT)
    android.tap_text("Coba Lagi")
    assert android.text(CAFE, timeout=25)
