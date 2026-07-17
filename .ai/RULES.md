# SMB-Q6R - Proje Kurallari

## Mimari Kurallar

### Klasor Yapisi

- `src/` - C++17 uygulama, donanim denetleyicileri ve OPC UA istemcisi
- `qml/` - Qt Quick 2 arayuzu, kaynaklar ve gomulu fontlar
- `symbols/` - Uretilen PLC sembol haritasi
- `tools/symbol-picker/` - CodeSys/OPC UA sembol secme araci
- `scripts/` - Host/cross build, deploy, ag ve cihaz kurulum betikleri
- `docs/` - Tasarim ve test belgeleri
- `vendor-demos/` - Donanim davranisini dogrulayan salt referans uygulamalar

### Kod Organizasyonu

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

- Build: `scripts/docker-build.sh`
- Run: `build-host/smb_q6r`
- Host build: `scripts/host-build.sh`
- Test: Ayri otomatik test paketi henuz yok; host veya ARM64 build ile dogrula.
- Son build/test: AI hafiza entegrasyonu belge/hook degisikligidir; JSON ve hook smoke testi yapildi.

Her anlamli degisiklikten sonra uygun build/test calistir. Calistirilamadiysa
nedenini `SESSION_BRIEF.md` ve final cevapta belirt.

## Gelistirme Kurallari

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

### Bekleyen Isler

- [ ] PLC joint pozisyonlarini canli goster.
- [ ] PLC alarm gorunumunu ekle.
- [ ] Struct node child discovery ekle.

### Tamamlananlar

- [x] AI hafiza sistemi kuruldu.
- [x] Faz 1 donanim diagnostigi ve Faz 1.5 OPC UA bootstrap tamamlandi.


