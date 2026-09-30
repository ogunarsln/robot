# Ekran

Pendant uygulamasi ve ekranda gorulen tum isler bu klasordedir.

Yeni ekran ve pendant calismalari bu agacin uygun alt klasorune eklenir;
proje kokune ekran kaynak dosyasi eklenmez.

- `app/`: Uygulama girisi, `HwIo` facade ve QML modeli.
- `hardware/`: LED, switch, buzzer, backlight ve matrix-key denetleyicileri.
- `ui/pages/`: Tam ekran sayfalari.
- `ui/components/`: Tekrar kullanilan QML bilesenleri.
- `ui/simulator/`: Host simulator cercevesi.
- `scripts/build/`: Host ve ARM64 build betikleri.
- `scripts/deploy/`: Cihaza kopyalama, calistirma ve autostart.
- `scripts/device/`: Cihaz izinleri ve donanim kurulumu.
- `reference/vendor-demos/`: Salt referans donanim demoları.

ARM64 build icin proje kokunden:

```bash
Ekran/scripts/build/docker-build.sh
```
