# SMB-Q6R - Proje Kurallari

## Mimari Kurallar

### Klasor Yapisi

- `PLC/` - OPC UA backend, sembol haritasi, symbol-picker ve PLC betikleri
- `Ekran/app/` - Uygulama girisi, QML modeli ve donanim facade katmani
- `Ekran/hardware/` - Pendant donanim denetleyicileri
- `Ekran/ui/` - Qt Quick sayfalari, bilesenleri, simulator ve fontlar
- `Ekran/scripts/` - Build, deploy ve cihaz yonetim betikleri
- `docs/` - Tasarim ve test belgeleri
- `Ekran/reference/vendor-demos/` - Donanim davranisini dogrulayan salt referans uygulamalar

### Kod Organizasyonu

- Yeni PLC haberlesme, sembol ve PLC arac calismalari `PLC/` altina kaydedilecek.
- Yeni ekran, QML, pendant donanimi ve cihaz calismalari `Ekran/` altina kaydedilecek.
- Proje kokune yeni kaynak veya calisma klasoru eklenmeyecek; kok sadece ortak build/config altyapisidir.
- Is mantigi, UI ve altyapi katmanlari mumkun oldugunca ayrilacak.
- Tekrar eden davranislar once mevcut yardimci/API/pattern icinde aranacak.
- Yeni abstraction sadece gercek tekrar veya karmasayi azaltinca eklenecek.
- Projeye ozel kararlar `memory/DECISIONS.md` icine yazilacak.

### Stil ve Tutarlilik

- Mevcut kod stiline uy.
- Dosya geneli ilgisiz formatlama yapma.
- Kullanici degisikliklerini geri alma.
- Buyuk refactor icin once onay al.

## Build ve Test Kurali

- Fiziksel jog tuslari basili tutulurken EV_KEY auto-repeat (value=2) olaylari PLC jog bitini birakilmis durumuna cevirmemeli; yalnizca value=1 basma ve value=0 birakma olaylari aktarilir.

- Build: `Ekran/scripts/build/docker-build.sh`
- Run: `build-host/smb_q6r`
- Host build: `Ekran/scripts/build/host-build.sh`
- Test: Ayri otomatik test paketi henuz yok; host veya ARM64 build ile dogrula.
- Son build/test: 2026-12-16 ARM64 RelWithDebInfo build ve pendant deploy basarili. Kullanici tercihiyle ACS JOG Temel ekraninda Yol hiz/ivme/yavaslama/jerk ve maks eklem hareketi; Gelişmiş ekranda eksen faktorleri ve Halt yavaslama gorunur. Canli maks eklem hareketi 5 derece; PLC restart varsayilani 45 derece ve henuz kalici degistirilmedi. PLC hareket komutu verilmedi.

Her anlamli degisiklikten sonra uygun build/test calistir. Calistirilamadiysa
nedenini `SESSION_BRIEF.md` ve final cevapta belirt.

## Gelistirme Kurallari

### GitHub Kaydi - Kullanici Tercihi (2026-09-30)

- Kullanici bu projedeki her guncellemenin GitHub reposuna kaydedilmesini istedi.
- Her anlamli guncelleme tamamlandiginda uygun dogrulamayi yap, ilgili kaynak/dokuman degisikliklerini commit et ve origin reposuna normal push yap. Yeniden onay isteme.
- Hedef repo: https://github.com/ogunarsln/robot.git; mevcut ana dal main. Gizli bilgiler ve ignore edilen build/gecici dosyalari gonderme.
- Uzak degisiklikleri once kontrol et; force push yapma. Push engellenirse yerel commit'i koru ve kullaniciya acikca bildir. Finalde commit ve push sonucunu belirt.

2026-09-30 ek dogrulama: cihaz yeniden acilisinda autostart/udev/PLC reconnect gozlemlendi. Servis Qt 5.15.10 ve xcb_egl ortam degiskenlerini acikca tanimlamali; user-manager ortam aktarimina guvenmemeli. Son ekran ENABLE ON ve canli J1-J6 dogrulandi; fiziksel mod/tus/deadman gecis testi bekliyor.

### Yeni Ozellik Eklerken

1. Mevcut benzer ornegi bul.
2. En kucuk guvenli degisikligi yap.
3. Gerekli test/build komutunu calistir.
4. `SESSION_BRIEF.md`, `RULES.md`, `CHANGELOG_MEMORY.md` guncelle.

### Bug Fix Yaparken

1. Semptomu ve muhtemel kok nedeni ayir.
2. Ilgili dosyanin sadece gereken bolumunu oku.
3. Fix'i dar kapsamli tut.
4. Mümkunse regresyon testi veya build ile dogrula.

### Koklu Degisiklikler - Once Onay Al

- Mimari katman degisimi
- Yeni harici kutuphane
- Veritabani/kalici veri semasi
- Public API veya dosya formati degisimi
- Buyuk dosya tasima/yeniden adlandirma

## Aktif Yol Haritasi

### Aktif Faz

**Faz 2 - PLC haberlesmesi (kismen tamamlandi)**

- [x] OPC UA istemci katmani ve CodeSys namespace browse/read/write/subscribe temeli.
- [ ] Namespace URI -> runtime index cozumlemesi.
- [ ] Pendant/PLC heartbeat ve watchdog.
- [ ] Baglanti kopmasinda exponential-backoff reconnect.
- [ ] Fiziksel jog ve mode switch durumlarini PLC'ye aktar.
- [x] Deadman surekli yoklama surumunu cihazda fiziksel olarak dogrula.

### Bekleyen Isler

- [ ] PLC joint pozisyonlarini canli goster.
- [ ] PLC alarm gorunumunu ekle.
- [ ] Struct node child discovery ekle.

### Tamamlananlar

- [x] AI hafiza sistemi kuruldu.
- [x] Faz 1 donanim diagnostigi ve Faz 1.5 OPC UA bootstrap tamamlandi.
- [x] Kaydirilabilir, acilir/kapanir sol navigasyon ve temel ekran sayfalari olusturuldu.
- [x] Ana Sayfaya kullanicinin STEP CAD verisinden uretilen etkilesimli robot goruntuleyici eklendi.


