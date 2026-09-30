# SMB-Q6R - Teknik Hafiza

Bu dosya proje hakkinda kalici teknik referanstir. Oturum basinda komple
okunmaz; sadece ihtiyac aninda ilgili bolumu okunur.

## Proje Ozeti

- Proje: SMB-Q6R
- Stack: C++17, CMake 3.16+, Qt 5.15/Qt Quick 2, open62541 OPC UA
- Ana kaynak dizini: `PLC/` ve `Ekran/`
- Build: `Ekran/scripts/build/docker-build.sh`
- Run: `build-host/smb_q6r`
- Host build: `Ekran/scripts/build/host-build.sh`
- Test: Ayri otomatik test paketi henuz yok.

## Dizin Haritasi

```text
PLC/backend/         OPC UA istemci katmani
PLC/symbols/         PLC sembol haritasi
PLC/tools/           PLC kesif ve sembol secim araclari
PLC/scripts/         PLC ag ve sembol uretim betikleri
Ekran/app/           Uygulama girisi ve QML bridge
Ekran/hardware/      Pendant donanim denetleyicileri
Ekran/ui/            Qt Quick sayfa ve bilesenleri
Ekran/scripts/       Build, deploy ve cihaz yonetimi
Ekran/reference/     Donanim referans uygulamalari
docs/                Tasarim ve test belgeleri
.ai/                 Proje baglami ve AI hafizasi
```

## Veri Akisi

Fiziksel girisler `HwIo` ve monitor siniflarindan Qt sinyalleriyle modele/QML'e
akar. PLC trafigi `PlcLink` worker thread'inde open62541 ile islenir; UI thread'i
network veya cihaz I/O ile bloklanmaz.

## Onemli Moduller

| Modul | Gorev | Not |
|-------|-------|-----|
| `HwIo` | Cihaz dosyalarinin tek sahipli erisimi | Host'ta simulator fallback |
| `PlcLink` | OPC UA connect/read/write/browse/subscribe | Worker QThread |
| `DiagnosticsModel` | Donanim durumunu QML'e sunar | Qt model/sinyal katmani |
| `Ekran/ui/` | 1280x800 dokunmatik pendant UI | QuickControls2 kullanilmaz |

## Entegrasyonlar

| Entegrasyon | Durum | Not |
|-------------|-------|-----|
| CodeSys PLC / OPC UA | Bootstrap tamam | `opc.tcp://192.168.0.2:4840`, namespace index su an 4 |
| HN00-09Q6 donanimi | Faz 1 tamam | `/dev/*` suruculeri, LED/switch/key mapping dogrulandi |
| open62541 v1.3.10 | Aktif | FetchContent ile statik link |

## Riskli Alanlar

- E-Stop ve enable yolu UI thread'inden bagimsiz kalmali.
- Donanim file descriptor'lari yalnizca `HwIo` tarafindan bir kez acilmali.
- CodeSys namespace index'i sabit kabul edilmemeli; runtime'da URI ile bulunmali.
- Heartbeat/reconnect tamamlanmadan PLC baglantisi uretim-guvenli sayilmaz.


