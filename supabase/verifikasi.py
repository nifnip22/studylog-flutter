"""Verifikasi proyek Supabase SIAM Mobile lewat REST + RPC (publishable key).

Jalankan setelah supabase/skema.sql ditempel di SQL Editor:

    python verifikasi.py
"""

import json
import urllib.error
import urllib.request
import uuid

URL = "https://ladwfdubomlixdhvybhg.supabase.co"
KEY = "sb_publishable_gT4WtE2gZjqAp75U3bk9nQ_m5CE0TsL"
NIM = "2311102441054"


def panggil(metode, jalur, badan=None, kunci=KEY):
    data = json.dumps(badan).encode() if badan is not None else None
    req = urllib.request.Request(
        URL + jalur,
        data=data,
        method=metode,
        headers={
            "apikey": kunci,
            "Authorization": "Bearer " + kunci,
            "Content-Type": "application/json",
            "Prefer": "return=representation",
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=20) as resp:
            teks = resp.read().decode() or "null"
            return resp.status, json.loads(teks)
    except urllib.error.HTTPError as galat:
        teks = galat.read().decode() or "null"
        try:
            isi = json.loads(teks)
        except json.JSONDecodeError:
            isi = teks
        return galat.code, isi


def main():
    lulus = 0
    gagal = 0

    def cek(nama, syarat, info=""):
        nonlocal lulus, gagal
        if syarat:
            lulus += 1
            print("PASS", nama, info)
        else:
            gagal += 1
            print("FAIL", nama, info)

    kode, mhs = panggil("GET", "/rest/v1/mahasiswa?select=nama&limit=1")
    cek("tabel mahasiswa terisi", kode == 200 and len(mhs) == 1, str(mhs)[:80])

    kode, mk = panggil("GET", "/rest/v1/mata_kuliah?select=kode")
    cek("mata_kuliah 8 baris", kode == 200 and len(mk) == 8, "jumlah=%d" % len(mk))

    kode, nilai = panggil("GET", "/rest/v1/nilai?select=sks")
    cek("nilai 12 baris", kode == 200 and len(nilai) == 12, "jumlah=%d" % len(nilai))

    kode, login = panggil(
        "POST", "/rest/v1/rpc/masuk", {"p_pengguna": "demo", "p_sandi": "123"}
    )
    cek("rpc masuk demo/123", kode == 200 and login.get("ok") is True, str(login)[:90])
    token = login.get("token") if isinstance(login, dict) else None

    kode, salah = panggil(
        "POST", "/rest/v1/rpc/masuk", {"p_pengguna": "demo", "p_sandi": "salah"}
    )
    cek("rpc masuk sandi salah ditolak", isinstance(salah, dict) and salah.get("ok") is False)

    kode, sesi = panggil("POST", "/rest/v1/rpc/cek_sesi", {"p_token": token})
    cek("rpc cek_sesi", kode == 200 and sesi.get("ok") is True, str(sesi)[:80])

    # catatan + trigger notifikasi
    cid = str(uuid.uuid4())
    kode, cat = panggil(
        "POST",
        "/rest/v1/catatan",
        {
            "id": cid,
            "nim": NIM,
            "mata_kuliah": "IF501",
            "judul": "Uji verifikasi",
            "isi": "Catatan uji otomatis dari verifikasi.py",
        },
    )
    cek("insert catatan", kode in (200, 201), str(kode))

    kode, notif = panggil(
        "GET",
        "/rest/v1/notifikasi?select=judul,isi,kategori&nim=eq.%s&order=id.desc&limit=1" % NIM,
    )
    cek(
        "trigger notifikasi catatan",
        kode == 200 and len(notif) == 1 and notif[0]["kategori"] == "catatan",
        str(notif)[:110],
    )

    kode, _ = panggil("DELETE", "/rest/v1/catatan?id=eq.%s" % cid)
    cek("hapus catatan", kode in (200, 204))

    kode, simpan = panggil(
        "POST",
        "/rest/v1/rpc/simpan_krs",
        {"p_nim": NIM, "p_status": "draft", "p_kode": ["IF501", "IF502", "IF503"]},
    )
    cek("rpc simpan_krs", kode == 200 and simpan.get("ok") is True, str(simpan)[:90])

    kode, daftar = panggil(
        "GET", "/rest/v1/krs_draf_mk?select=kode&nim=eq.%s" % NIM
    )
    cek("krs_draf_mk 3 baris", kode == 200 and len(daftar) == 3, str(daftar)[:80])

    kode, ajukan = panggil("POST", "/rest/v1/rpc/ajukan_krs", {"p_nim": NIM})
    cek("rpc ajukan_krs", kode == 200 and ajukan.get("ok") is True, str(ajukan)[:80])

    kode, notif2 = panggil(
        "GET",
        "/rest/v1/notifikasi?select=judul&nim=eq.%s&kategori=eq.krs&order=id.desc&limit=1"
        % NIM,
    )
    cek(
        "trigger notifikasi krs",
        kode == 200 and len(notif2) == 1,
        str(notif2)[:90],
    )

    kode, keluar = panggil("POST", "/rest/v1/rpc/keluar", {"p_token": token})
    cek("rpc keluar", kode == 200 and keluar.get("ok") is True)

    kode, kirim1 = panggil(
        "POST",
        "/rest/v1/rpc/kirim_laporan",
        {
            "p_client_id": "uji-verifikasi-1",
            "p_title": "AC ruang IFB5A mati",
            "p_category": "Pendingin Ruangan",
            "p_description": "AC menyala tetapi tidak mengeluarkan udara dingin sejak pagi.",
            "p_priority": "tinggi",
            "p_punya_foto": False,
        },
    )
    cek(
        "rpc kirim_laporan (baru)",
        kode == 200 and kirim1.get("ok") is True and kirim1.get("duplikat") is False,
        str(kirim1)[:90],
    )

    kode, kirim2 = panggil(
        "POST",
        "/rest/v1/rpc/kirim_laporan",
        {
            "p_client_id": "uji-verifikasi-1",
            "p_title": "AC ruang IFB5A mati",
            "p_category": "Pendingin Ruangan",
            "p_description": "AC menyala tetapi tidak mengeluarkan udara dingin sejak pagi.",
            "p_priority": "tinggi",
            "p_punya_foto": False,
        },
    )
    cek(
        "rpc kirim_laporan idempoten",
        kode == 200
        and kirim2.get("duplikat") is True
        and kirim2.get("server_id") == kirim1.get("server_id"),
        str(kirim2)[:90],
    )

    panggil("DELETE", "/rest/v1/laporan_fasilitas?client_report_id=eq.uji-verifikasi-1")
    kode, sisa_lap = panggil("GET", "/rest/v1/laporan_fasilitas?select=id")
    cek("hapus laporan uji", kode == 200 and len(sisa_lap) == 0, "jumlah=%d" % len(sisa_lap))

    print("\n%d lulus, %d gagal" % (lulus, gagal))
    return 0 if gagal == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
