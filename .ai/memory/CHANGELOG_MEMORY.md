# SMB-Q6R - Degisiklik Hafizasi

Yeni girisleri en uste ekle. Eski ve uzun detaylari `CHANGELOG_ARCHIVE.md`
dosyasina tasi.

## 2026-12-16 - Fiziksel jog tusu auto-repeat duzeltmesi

- Linux EV_KEY value=2 tekrar olaylari jog release olarak PLC'ye iletiliyordu; tekrarlar artik yok sayiliyor, basili tutma durumu ilk press ile release arasinda korunuyor.
- PLC SMC_GroupJog2 MaxAngularDistance sinirinin de tek basista hareket mesafesini sinirladigi belirlendi; PLC projesi bu degisiklikte degistirilmedi ve fiziksel hareket testi yapilmadi.
- ARM64 Docker build basarili; binary pendant cihaza yuklenip servis active/0 restart ve OPC UA Activated dogrulandi.

## 2026-12-16 - ACS temel yol dinamikleri geri alindi


- Kullanici istegiyle ACS Temel sekmesine Yol hizi, Yol ivmesi, Yol yavaslamasi ve Yol jerk geri alindi; besinci satir maks eklem hareketi.
- ACS Gelişmiş sekme eksen hiz/ivme/jerk faktorleri ve halt yavaslamayi gosterir.
- ARM64 build/deploy ve cihazda iki sekmenin yerlesimi dogrulandi; parametre degerleri korunuyor, hareket komutu verilmedi.

## 2026-12-16 - ACS gelismis yol parametrelerini geri getir

- ACS Gelişmiş sekmesine Yol hizi, Yol ivmesi, Yol yavaslamasi; mevcut Yol jerk ve Halt yavaslama ile birlikte eklendi. Birimler CODESYS'in genel u/s, u/s2, u/s3 tanimina gore gosterilir.
- Temel sekmedeki eksen faktorleri korunur; PLC parametre adresleri degismez.
- ARM64 build ve cihaz ekran goruntusu dogrulandi. Restartta MaxAngularDistance PLC varsayilani 45 dereceye dondugu goruldu; canli deger 5 dereceye geri alindi, kalici PLC varsayilani degistirilmedi.

## 2026-12-16 - ACS jog dinamikleri

- ACS temel ekrani hiz, ivme ve jerk icin PLC eksen limitlerine uygulanan faktorleri ve maks eklem hareketini gosterir.
- ACS'de yaniltici mm/s ve mm/s2 temel alanlari kaldirildi; eski yol parametreleri PLC'de degistirilmedi.
- Faktor slider girislerinde 0 yasaklandi; CODESYS gecerlilik araligi 0 < faktor <= 1 korunur.
- PLC proje arsivindeki 50/500/500/10000 ve 0.2 varsayilanlari incelendi; bunlar fiziksel eksen limitlerinin dogrulandigi anlamina gelmez.
- Kaydiricilarin value degisiminden panel ozelligine geri yazmasi kaldirildi; sayfa yeniden acilisinda parametreler korunur. Cihazda onceki 0.20 faktorler ve 5.0 derece mesafe yeniden ayarlanip tekrar acilisla dogrulandi.

## 2026-12-16 - Tum koordinatlarda 3D gorunum

- 3D robot ACS disinda da gorunur. Son ACS eklem acilari varsa son durus; yoksa sematik sifir durusu gosterilir.
- ACS disindaki 3D gorunum "canli degil" etiketi tasir; X/Y/Z/A/B/C eklem acilarina aktarilmaz.
- Alttaki konum seridi secilen koordinat sistemine gore canli PLC degerlerini gostermeye devam eder.

## 2026-12-16 - Koordinat gorunumunde birimler ve kaynak ayrimi

- `CurrentPosition.v` degerleri secili koordinat sistemine gore etiketlenir: ACS J1-J6 derece; MCS/WCS/TCS X/Y/Z mm, A/B/C derece.
- ACS disindaki kartezyen degerler 3D robotun eklem acisi olarak kullanilmaz. Baglanti veya yeni koordinat verisi beklenirken --- gosterilir.
- ACS modundaki JOG dugmeleri J1-J6 olarak etiketlenir; PLC'ye giden eksen indeksleri degismez.
- ARM64 build ve cihazda dort koordinat modunun ekrani dogrulandi. PLC hareket komutu verilmedi.
- PLC'de alti gercek eksen pozisyonunun ayri OPC UA sembolleri henuz bulunmadigindan tum modlarda surekli J1-J6 gosterimi bekliyor.

## 2026-09-30 - Pendant yeniden kurulum ve servo feedback

- Kullanici her proje guncellemesinin GitHub'a commit/push edilmesini istedi; kalici tercih RULES ve SESSION_BRIEF'e kaydedildi. Biriken kaynak, UI/PLC ve deploy degisiklikleri GitHub kaydina dahil edildi.
- Son kontrol: disaridan reboot gozlemlendi; autostart, kalici izinler ve PLC reconnect basarili. Erken user service Qt 5.12.8/GL fallback kullandigi icin iki servis sablonuna Qt 5.15.10/xcb_egl ortami eklendi. Restart sonrasi Qt 5.15.10 ve GPU renderer hatasiz; son ekran ENABLE ON ve canli 6 eksen pozisyonuyla dogrulandi.
- Canli OPC UA salt-okuma testi: PLC_PRG.pw.Status Good/Boolean; eski MC_Power_0.Status BadNodeIdUnknown. C++ LED ve QML ENABLE gostergesi pw.Status adresine tasindi.
- Bilinmeyen servo feedback OFF yerine ---; fiziksel mod ilk okunana kadar STOP secili gorunmuyor.
- Pendant uzerinde eksik udev izinleri kuruldu; matrix/rotary plugdev kurallari kaynak kurulumuna da eklendi. Root olarak uygulama calistirilmadi.
- ARM64 RelWithDebInfo build, SHA256 eslesmeli deploy ve enabled user service dogrulandi. Tek surec, 0 restart, tum HW FD'leri gercek modda acildi. Backlight ayni-deger yazma testi basarili.
- PLC 192.168.1.2:4840: Activated, CurrentPosition.v 6 Double, iCoordSystem UInt32, PendantConnected TRUE; pw.Status once TRUE, son kontrol FALSE. Mod ilk frame ve fiziksel tus/deadman gecisleri ile reboot testi bekliyor. Hareket komutu verilmedi.

## 2026-07-21

### ENABLE bilinmiyor durumu duzeltmesi

- Pendant uzerinde eksik olan `192.168.0.245/24` PLC ag aliasi calisan arayuze ve `/etc/netplan/01-netcfg.yaml` kalici ayarina geri eklendi.
- Ortak QML kabugu acilista `opc.tcp://192.168.0.2:4840` adresine otomatik baglanacak sekilde guncellendi.
- Onceki netplan dosyasi `/etc/netplan/01-netcfg.yaml.smb-q6r.bak` olarak yedeklendi.
- Dogrulama: PLC ping 2/2 basarili (~1 ms), OPC UA SecureChannel acik ve SessionState Activated.

### Ortak motor ve pendant mod durumu

- Tum sayfalarda gorunen ust cubuga kompakt `ENABLE ON/OFF` LED gostergesi eklendi.
- Motor durumu PLC OPC UA `GVL.Enable` sembolune baglandi ve baglanti kurulunca kabuk seviyesinde abone oluyor.
- PLC baglantisi veya ilk deger yokken yaniltici ON/OFF yerine `ENABLE ---` gosteriliyor.
- Pendant arkasindaki fiziksel anahtar durumu AUTO, STOP ve MAN segmentleriyle tum sayfalarda gosteriliyor.
- Build/Test: Docker Qt 5.12.8 ARM64 build basarili; 192.168.1.245 cihazina deploy edildi, servis aktif ve QML baslatma hatasi yok.

### Sag arac paneli iskeleti

- Ortak ust cubugun sagina `...` ac/kapat dugmesi eklendi.
- Dugme, soldaki navigasyonla ayni genislik ve koyu stile sahip bos bir sag panel aciyor.
- Sag ve sol paneller birbirini kapatiyor; dis alana dokunma ve 5 saniye etkilesimsizlik paneli kapatiyor.
- Alarm olay cubugu yeni dugmeyle cakismamasi icin sola kaydirildi.
- Build/Test: Docker Qt 5.12.8 ARM64 build basarili; 192.168.1.245 cihazina deploy edildi ve servis calisir durumda dogrulandi.

## 2026-07-20

### Ana Sayfa operator paneli

- Ust bilek motoru kaldirildi; gorunen motorlar J1-J3 taban/omuz grubuna tasindi ve J1 1.5 kW, J2/J3 1 kW oranlarinda olceklendi.
- Kullanici SM08-DX-0100B1 ve SM13-DX-150B1 SolidWorks parcalarini sagladi; ortamda SLDPRT donusturucusu olmadigi icin gercek mesh entegrasyonu STEP/STL dis aktarimini bekliyor.
- STL yuzey normalleri keskin kenarlar korunarak yumusatildi; cift yonlu isik, kenar ve parlaklik vurgulari eklendi.
- Omuz, dirsek ve bilege eklem hiyerarsisini izleyen grafit motor govdeleri ile SMB kirmizi kapaklari eklendi.
- Son gorunum cihaz ekran goruntusuyle kontrol edildi; uygulama PID 2397 ile calisiyor ve OpenGL/QML hatasi yok.
- BSD lisansli ROS-Industrial M-6iB STL parcalari projeye alindi ve lisans metni modelle birlikte paketlendi.
- Qt3D gerektirmeyen `QQuickFramebufferObject`/OpenGL goruntuleyici eklendi; gercek base ve link_1..link_6 meshleri URDF eklem zinciriyle hareket ediyor.
- Kamera dokunarak dondurulabilir; `jointAngles` J1-J6 dizisi sonraki PLC entegrasyonuna hazirdir.
- Robot sahnesi acik gri-beyaz stüdyo arka planina alindi; ARM64 build/deploy ve cihaz ekran goruntusuyle dogrulandi.
- Statik fotograf yaklasimi kaldirildi; yatay/dikey kamera dondurmeli eklemli model SMB Technics kirmizi, grafit ve metalik gri paletiyle geri getirildi.
- Gercekci robot gorseline dokunmatik X/Y tasima, `+/-` yakinlastirma ve gorunumu sifirlama kontrolleri eklendi.
- Robot panelindeki model/marka yazisi kaldirildi; basit Canvas cizimi gercekci, markasiz endustriyel robot renderiyla degistirildi.
- Sol bolume aktif ogretme programi, calisma durumu ve aktif satir takibi paneli eklendi.
- Sag bolume FANUC M-6i gorunumlu, SMB motor/surucu kimlikli alti eklem robot onizlemesi eklendi.
- Robot kamerasi dokunarak/surukleyerek dondurulebilir; J1-J6 acilari icin veri arayuzu hazirdir.
- PLC/OPC UA sembol baglantisi bu adimda bilerek yapilmadi; program ve joint verileri guvenli onizleme durumunda.
- Build/Test: Docker Qt 5.12.8 ARM64 build basarili; 192.168.1.245 cihazina deploy edildi, QML runtime hatasi yok.

### Pendant ekran navigasyonu

- Uygulama acilisi `Ana Sayfa` olacak sekilde yeni navigasyon kabugu eklendi.
- Tum sayfalarda kullanilabilen, icerigin uzerine acilan ve dikey kaydirilabilen sol menu eklendi.
- Ana Sayfa, JOG, Ogretme, Alarmlar, I/O, Kalibrasyon, Ayarlar, Yetkilendirme ve Teach Ekran rotalari olusturuldu.
- Mevcut donanim diagnostigi ve PLC Console arayuzu `Teach Ekran` rotasina tasindi.
- Build/Test: Docker Qt 5.12.8 ARM64 build basarili; binary 192.168.1.245 cihazina deploy edildi ve kiosk uygulamasi baslatildi.

## 2026-07-17

### Deadman okuma guvenilirligi

- `/dev/buttonstop` icin mod anahtarinin baslangic zamanlayicisindan bagimsiz 50 ms yoklama eklendi.
- S1/S2 ve ham cerceve degisimleri cihaz loguna eklendi.
- QML deadman S1/S2/raw gostergeleri kopya durum yerine DiagnosticsModel'e dogrudan baglandi.
- QML mode Auto/Manual/Stop ve raw gostergeleri DiagnosticsModel'e dogrudan baglandi; mod degisim logu eklendi.
- Cihazdaki backlight sysfs izni ve udev kurali `plugdev` icin 0664 yapildi; 65 parlaklik yazma testi basarili.
- LED tile durumu `diag.ledMask` ozelligine dogrudan baglandi; fiziksel port ioctl komutlari loglandi.
- Build/Test: ARM64 build/deploy basarili; cihazda `10000000` (S1=1, S2=0) canli okundu.

### Proje agaci PLC ve Ekran olarak ayrildi

- OPC UA backend, semboller, picker ve PLC betikleri `PLC/` altina tasindi.
- Uygulama, donanim, QML, build/deploy ve vendor referanslari `Ekran/` altina tasindi.
- CMake, QRC, codegen, script ve VS Code include yollari guncellendi.
- `PLC/README.md` ve `Ekran/README.md` hizli klasor rehberleri eklendi.
- VS Code Explorer ortak altyapiyi gizleyip yalnizca `PLC` ve `Ekran` calisma alanlarini gosterecek sekilde ayarlandi.
- Build/Test: ARM64 RelWithDebInfo build, deploy ve cihaz smoke testi basarili.

### Pendant kiosk ekran boyutu duzeltildi

- Gercek cihaz algilamasi tekil `/dev` erisim durumundan ayrildi.
- Donanim izin hatalari artik 1600x1000 host simulator arayuzunu tetiklemiyor.
- Hedef cihaz arayuzu 1280x800 fullscreen kiosk olarak aciliyor.
- Build/Test: ARM64 build ve 192.168.1.245 cihaz deploy/run testi.
- Cihazda kalici udev izinleri kuruldu; fiziksel buton ve matrix-key erisimi dogrulandi.

### AI hafiza sistemi kuruldu

- Eklenenler: `.ai/INDEX.md`, `.ai/RULES.md`, `.ai/memory/`, `.ai/hooks/`, `.ai/skills/design/`
- Guncellenenler: `.claude/settings.json`, `CLAUDE.md`
- Build/Test: Settings JSON parse ve session hook smoke testi; C++ kaynaklari degismedi.
- Not: Mevcut proje belgeleri ezilmedi; yeni kisa-hafiza protokolu bunlara baglandi.


## 2026-07-20

### Ana Sayfa alarm event seridi

- Alarm seridi sag ustte 560x34 px kompakt boyuta getirildi.
- Ust bardaki PLC BEKLEMEDE/BAGLI ve mod/tire rozetleri kaldirildi.
- Kritik, yuksek, uyari ve bilgi onceliklerini renk/sira ile gosteren kayan AlarmEventBar eklendi.
- Birden fazla alarm 3.2 saniyede sirayla gosteriliyor; alarm yokken yesil Aktif alarm yok durumu gorunuyor.
- Simulasyon hareket isteginde deadman serbestse hareket engelleniyor ve SAFE-001 yuksek oncelikli alarmi ekleniyor.
- Acil-stop icin guvenilir ayri durum henuz facade tarafinda olmadigindan sahte alarm uretilmedi; PLC sembolu ayni `alarmEvents` API'sine baglanacak.
- ARM64 build, cihaz deploy ve alarm seridi yerlesimi ekran goruntusuyle dogrulandi.

### Program secimi ve sahne tasima

- Sahne tasima ofsetleri donen CAD X/Y sisteminden ekran koordinatlarina alindi; ok yonleri tum kamera acilarinda sabit davranir.
- Aktif Programlar basligi, ogretme monitoruyle ayni koyu kart basligina donusturuldu.
- Secili program icin Calistir/Durdur dugmesi ve 750 ms satir ilerlemeli PLC'siz ekran simulasyonu eklendi.
- Simulasyon aktif satiri, J1-J6 gosterge degerlerini ve 3D robotun taban ekseni hareketini guncelliyor; fiziksel cikis uretmiyor.
- Program 02 simulasyonu cihazda DURDUR durumu, aktif satir ve hareket eden robotla dogrulandi.
- Aktif Programlar kaydirma gostergesi 8 px genislikte koyu mavi ve minimum 34 px yukseklikte belirginlestirildi.
- Aktif Programlar karti 210 px'ten 170 px'e kucultuldu; alttaki ogretme monitorune daha fazla alan verildi.
- Program secim ve komut takip ListView'larina gorunur dikey kaydirma gostergeleri eklendi.
- Sol sutun ustune kaydirilabilir ve secilebilir Aktif Programlar karti eklendi.
- Secilen programin adi ve komut satirlari alttaki kucultulmus aktif ogretme monitorune aktariliyor.
- Program listesi ileride OPC UA tarafindan degistirilebilecek `availablePrograms` UI sozlesmesine baglandi.
- Robot kartina sahneyi zemin X/Y yonlerinde tasiyan dort yonlu dokunmatik kontrol eklendi.
- C++ 3D goruntuleyiciye sinirli `sceneX/sceneY` ozellikleri eklendi; degisimde tek kare render aliniyor.
- ARM64 build, cihaz deploy ve ekran goruntusuyle yerlesim dogrulandi.

### Robot koordinat eksenleri

- Zemin izgarasina X kirmizi, Y yesil ve Z mavi olacak sekilde 3B koordinat takimi eklendi.
- Eksenler konik ok uclari ve cift tarafli 3B X/Y/Z harfleriyle robotun kamera donusune dahil edildi.
- ARM64 build, cihaz deploy ve ekran goruntusuyle renk/konum dogrulandi.

### Ana Sayfa sade gorunum

- Aktif program kartindaki SATIR/KOMUT sutun basligi ve BEKLEMEDE rozeti kaldirildi.
- Robot kartindaki CANLI ROBOT GORUNUMU, SIFIRLA ve HAZIR ust seridi tamamen kaldirildi.
- 3D goruntu alani kaldirilan ust seridin yerine kadar genisletildi.
- ARM64 build, cihaz deploy ve ekran goruntusuyle yerlesim dogrulandi.

### Navigasyon okunabilirligi ve rota senkronu

- Toolbar acikken 5 saniye etkilesim olmazsa otomatik kapaniyor; menu secimi ve liste kaydirma zamanlayiciyi yeniliyor.
- Ana Sayfa ayri kalici Loader icinde tutuluyor; gizlendiginde CAD/GPU kaynaklari korunuyor ve geri donuste sadece gorunurluk degisiyor.
- Cihazda kalici Ana Sayfa modeliyle bellek kullanimi yaklasik %7.5 olarak dogrulandi.
- 3D FBO'nun her kare sonunda kendini tekrar cizdirmesi kaldirildi; kararlı durumda cihaz sureci %0 CPU ile uyuyor ve sadece veri/kamera degisiminde render oluyor.
- Sayfa secimi toolbar'i kapatmiyor; kapatma yalnizca menu dugmesi veya menu disindaki icerik dokunusuyla yapiliyor.
- Acilir menunun genisligi, satir yuksekligi, ikonlari ve metinleri buyutuldu.
- Ayni Placeholder QML kaynagini kullanan JOG/Ogretme gibi rotalarda baslik ve ikon secilen anahtarla yeniden senkronlaniyor.
- Menu acikken dis icerik alanina dokunma menuyu kapatiyor.
- Teach ekranindan Placeholder rotasina gecisteki Loader zamanlama uyarisi ertelenmis ve guvenli ozellik kontroluyle giderildi.
- ARM64 build, cihaz deploy, menuyu kapatma ve cihaz log smoke testi basarili.

### Robot tabani ve kamera duzeni

- Alt kirmizi CAD kutulari ile siyah alt/ust kablo muhafazalari goruntuden cikarildi.
- Yanlislikla gizlenen sari tasiyici ve eklem parcalari geri getirildi; yapay eklem gobegi kaldirildi.
- Robot tabanina perspektif zemin izgarasi eklendi.
- Kamera orbiti model merkezinden taban orijinine alindi; suruklemede taban izgara uzerinde sabit kaliyor.
- Varsayilan kamera mesafesi tam robot kadraja girecek sekilde ayarlandi.
- ARM64 build, cihaz deploy ve ekran goruntusuyle dogrulama basarili.

### STEP CAD robot modeli

- Kullanici tarafindan saglanan M-20iA/35M STEP AP214 montaji 20 ayri STL goruntu parcasina donusturuldu.
- Mesh yogunlugu pendant GPU icin 0.8 mm dogrusal ve 0.35 radyan acisal sapmayla optimize edildi.
- Ana ekran goruntuleyicisi yeni CAD modelini orijinal sari, grafit ve kirmizi renk duzeninde gosteriyor.
- CAD Z-up koordinat sistemi ekran Y-up sistemine donusturuldu; dokunmatik kamera dondurme/yakinlastirma korundu.
- ARM64 build ve 192.168.1.245 cihaz deploy/gorsel smoke testi basarili.
### Gecici sistem yuk gostergesi

- Sayfa yerlesimlerini degistirmeyen, tum rotalarin uzerinde gorunen alt-orta gelistirici gostergesi eklendi.
- CPU yuku `/proc/stat`, Mali GPU yuku devfreq `load` dugumu ve RAM yuku Linux `sysinfo()` ile saniyede bir okunuyor.
- Cihazda CPU %13, GPU %0 ve RAM %43 degerleriyle canli okuma gorsel olarak dogrulandi.
- Bu gosterge gecicidir ve son kullanici surumunde kaldirilacaktir.
### Ortak sayfa basligi ve alarm event alani

- Ana Sayfa icindeki ust bar NavigationShell seviyesine tasindi.
- Secilen rotanin adi Ana Sayfa, JOG, Ogretme, Alarmlar, I/O, Kalibrasyon, Ayarlar, Yetkilendirme ve Teach Ekran icin ortak ust alanda gosteriliyor.
- Ana Sayfada uretilen alarm event listesi tum sayfalardaki ortak alarm cubugunda gorunmeye devam ediyor.
- Ana Sayfa ve JOG gecisleri cihaz ekran goruntuleriyle dogrulandi.
### Toolbar CPU optimizasyonu

- Yazilimsal OpenGL uzerinde pahali tam ekran harmanlamaya yol acan drawer genislik ve saydamlik animasyonlari kaldirildi.
- Gecici CPU/GPU/RAM gostergesinin ornekleme zamanlayicisi toolbar acikken durduruluyor; toolbar kapaninca otomatik yeniden basliyor.
- SistemMetrics yalnizca bir deger gercekten degistiginde QML degisim sinyali uretiyor.
- Cihazda toolbar acik ve kararli halde ardisik uc surec CPU ornegi %0 olarak dogrulandi.
### Teach Ekran marka metni temizligi

- Teach Ekran ic ust basligindaki `SMB-Q6R Teach Pendant Hardware Mapping` ve cihaz kodu metinleri kaldirildi.
- Sag taraftaki LED/SWT/BUZ/BL/KEYS/PLC durum gostergeleri korunarak bosluk birakilmadi.
- ARM64 build, cihaz deploy ve ekran goruntusuyle dogrulandi.
### Kapali toolbar gorunumu

- Toolbar kapaliyken sayfa listesinin ikonlari ve aktif sayfa mavi blogu tamamen gizleniyor; yalnizca menu dugmesi kaliyor.
- Toolbar acildiginda tum sayfa listesi geri geliyor ve mevcut sayfa mavi secili olarak gosteriliyor.
- Kapali ve acik durumlar cihaz ekran goruntuleriyle dogrulandi.
### Teach Ekran ust alan temizligi

- LED, SWT, BUZ, BL, KEYS ve PLC durum satiri kaldirildi.
- HARDWARE ve PLC CONSOLE sekme cubugu kaldirildi; Teach Ekran dogrudan donanim panellerini gosteriyor.
- Paneller kaldirilan 114 piksellik alani kullanacak sekilde yukariya genisletildi.
- ARM64 build, cihaz deploy ve ekran goruntusuyle dogrulandi.
### Performans gostergesi toolbar baglantisi

- CPU/GPU/RAM gostergesinin toolbar acikken gizlenmesi ve orneklemeyi durdurmasi kaldirildi.
- Gostergeler toolbar acik veya kapali fark etmeksizin saniyede bir guncelleniyor.
- Toolbar acik durum cihaz ekran goruntusuyle dogrulandi.
### 3D render CPU optimizasyonu

- Cihazda Rockchip DRI yuklenemedigi ve Qt XCB'nin yazilimsal OpenGL'e dustugu dogrulandi; `xcb_egl` denemesi EGLConfig uyumsuzluguyla basarisiz oldu ve normal baslatma otomatik geri yuklendi.
- Yazilimsal renderer icin pahali 4x MSAA kapatildi; goruntu tam ekran cozumunurlugunde korundu.
- Orijinal 120167 ucgenlik STL seti korunarak 31782 ucgenlik geri alinabilir LOD seti uretildi ve QRC bu sete yonlendirildi.
- Kamera suruklemesi render kuyrugu olusturmuyor; hedef aci dokunma boyunca toplanip parmak birakildiginda tek kez ciziliyor.
- Ayni cihaz hareket testinde surekli render tepe yuku yaklasik %235'ten %27 seviyesine indi; kararli durumda %0 goruldu.
### 3D kamera tepki dengesi

- Yalnizca dokunma sonunda render yaklasimi tepkisiz hissedildigi icin kaldirildi.
- Kamera surukleme sirasinda 125 ms aralikli canli ara acilar gosteriyor ve dokunma sonunda kesin hedef aciyi ciziyor.
- Mali X11 EGL hook testi Qt 5.12 EGLConfig uyumsuzlugu nedeniyle basarisiz oldu; uygulama normal XCB baslatmasina otomatik geri dondu.
- Yazilimsal renderer nedeniyle canli surukleme aninda CPU yuksek kalir; kalici cozum uyumlu Mali/Qt grafik yigini kullanmaktir.
### Koordinat secimi ve JOG 3D gorunumu

- Ana Sayfa sag robot panelinin altina ACS, MCS, WCS ve TCS secilebilir dugmeleri eklendi; sol aktif program yerlesimi degistirilmedi.
- JOG placeholder sayfasi ayni RobotVisualizer modeli ve koordinat secicisini kullanan gercek JOG sayfasiyla degistirildi.
- Secilen koordinat sistemi NavigationShell seviyesinde tutuluyor ve Ana Sayfa/JOG arasinda senkron kaliyor.
- Ikinci 3D sahne yalnizca JOG sayfasi acikken Loader tarafindan yukleniyor.
- MCS secimi ve iki sayfa arasindaki senkron cihaz ekran goruntuleriyle dogrulandi.
### JOG iki kolonlu yerlesim

- JOG sayfasindaki RobotVisualizer tam ekran genisliginden sol %53 kolona alindi.
- Koordinat sistemi secicisi robot paneliyle ayni genislikte sol altta tutuldu.
- Sag kolon sonraki JOG butonlari ve hareket kontrolleri icin bos birakildi.
- Cihaz deploy ve ekran goruntusuyle yerlesim dogrulandi.
### JOG render sag kolon duzeltmesi

- Kullanici yon duzeltmesiyle JOG RobotVisualizer ve koordinat secicisi sol kolondan sag kolona tasindi.
- Sag kolon Ana Sayfa robot paneliyle ayni yatay hizalama ve genislik formulunu kullaniyor.
- Sol kolon gelecek JOG hareket kontrolleri icin bos birakildi.
- Cihaz deploy ve ekran goruntusuyle dogrulandi.
### Kartezyen JOG buton paneli

- Yalnizca JOG sayfasinin sol kolonuna endustriyel pendant stilinde Kartezyen JOG paneli eklendi.
- Dogrusal grup X-/X+, Y-/Y+, Z-/Z+; yonelim grubu A-/A+, B-/B+, C-/C+ butonlarini iceriyor.
- Basili buton mavi durum geri bildirimi veriyor; her buton PLC baglantisi icin jogPressed ve jogReleased sinyalleri uretiyor.
- Panel ustundeki ACS/MCS/WCS/TCS rozeti ortak koordinat secimiyle senkron calisiyor.
- Cihazda buton adlari, basili durum ve iki kolon yerlesimi ekran goruntusuyle dogrulandi.
### Ana Sayfa ve JOG gecis hizlandirmasi

- HomePage ve JogPage icindeki iki ayri RobotVisualizer kaldirildi.
- Tek RobotVisualizer NavigationShell seviyesinde kalici tutuluyor ve Ana Sayfa/JOG tarafindan ortak kullaniliyor.
- Sayfa gecislerinde CAD meshleri ve OpenGL context artik olusturulmuyor veya yok edilmiyor; yalnizca hafif QML kontrol katmani degisiyor.
- JOG acilisi ve Ana Sayfa donusu secimden 0.3 saniye sonraki cihaz ekran goruntulerinde tamamen hazir olarak dogrulandi.
### JOG tekrar eden baslik temizligi

- Sol paneldeki KARTEZYEN JOG koyu baslik seridi ve tekrar eden koordinat rozeti kaldirildi.
- Dogrusal ve Yonelim buton gruplari bosalan alana yukari tasindi.
- Ortak ust JOG sayfa basligi korunarak cihaz ekran goruntusuyle dogrulandi.
### JOG hareket parametre sliderlari

- JOG sol panelinin altina bes kompakt dokunmatik slider eklendi: Hiz, Ivme, Yavaslama, Maks. Dogrusal Mesafe ve Maks. Acisal Mesafe.
- Her parametre slider yaninda canli sayisal degerini ve mm/s, mm/s2, mm veya derece birimini gosteriyor.
- Baslangic degerleri sirasiyla 100, 500, 500, 10.0 ve 5.0 olarak tanimlandi; daha sonra CODESYS degiskenlerine baglanabilecek QML ozellikleri hazirlandi.
- Cihazda Hiz slideri 362 mm/s degerine dokunmatik degistirilerek davranis dogrulandi.
### Kalici cihaz otomatik baslatma

- `deploy/device/smb-q6r.service` kullanici systemd servisi olusturuldu ve cihazda `default.target` icin etkinlestirildi.
- LightDM otomatik Tronlong oturumu acildiginda uygulama DISPLAY=:0 uzerinde kendiliginden basliyor.
- Uygulama kapanir veya cokerse `Restart=always` ile 2 saniye sonra yeniden aciliyor.
- PID 1123 kontrollu sonlandirildi ve PID 1163 ile otomatik yeniden baslama; servis enabled/active durumu dogrulandi.
- Bundan sonraki deploylarda once `systemctl --user stop smb-q6r.service`, kopyalama sonrasi `systemctl --user start smb-q6r.service` kullanilmali.
### 2026-09-02 - Ortak ust bar fiziksel mod gostergesi

- Yeni pendant icin LED, switch, deadman, PWM ve input aygit izinleri kalici udev kurallariyla kuruldu.
- Teach Ekran dogru guncellenirken stale kalabilen ortak AUTO/STOP/MAN gostergesi `diag.mode` degerine dogrudan baglandi.
- ARM64 RelWithDebInfo build yeni cihaza deploy edildi; tum aygitlar acildi ve OPC UA oturumu Activated oldu.
### 2026-09-02 - ENABLE yanlis pozitif duzeltmesi

- Ust bardaki ENABLE durumu gercek surucu durumu olmayan `tServoEnable.Q` zamanlayici cikisindan ayrildi.
- PLCopen `MC_Power_0.Status` geri beslemesi hedeflendi; yeni PLC uygulamasi bu NodeId'yi yayinlamadigi icin arayuz guvenli bicimde `ENABLE ---` gosteriyor.
- ARM64 RelWithDebInfo build/deploy sonrasi PLC oturumu Activated ve yanlis `ENABLE ON` durumunun kalktigi ekran goruntusuyle dogrulandi.
### 2026-09-02 - TCS uc islevci koordinat eksenleri

- Robot3DView'e TCS seciminde etkinlesen `toolAxesVisible` ozelligi eklendi.
- Kirmizi X, yesil Y ve mavi Z eksen takimi tam J1-J6 ileri kinematik donusum zinciriyle uc flansina baglandi.
- TCS dugmesi, uc eksen konumu ve etiketleri ARM64 deploy sonrasi cihaz ekran goruntusuyle dogrulandi.
### 2026-09-02 - TCS J6 flans merkezi

- TCS eksen takimindaki 95 mm ileri ofset kaldirildi.
- Koordinat orijini RoboDK referansindaki gibi son eksen/J6 flans merkezine yerlestirildi.
- Tam J1-J6 donusum mirasi korundu; eksen takimi son eksenle birlikte konum ve yon degistiriyor.
- ARM64 deploy sonrasi TCS secimi cihaz ekran goruntusuyle dogrulandi.
### 2026-09-02 - TCS RoboDK okunabilirligi

- Uc koordinat eksenlerinin boyu ve kalinligi pendant ekraninda okunacak sekilde yaklasik yuzde 67 artirildi.
- TCS eksenleri robot CAD meshinden sonra foreground olarak cizilerek Z ekseninin bilek icinde kaybolmasi engellendi.
- Yeni gorunum ARM64 deploy sonrasi cihaz ekran goruntusuyle dogrulandi.
### 2026-09-02 - Gercekci TCS baz yonelimi

- Onceki dunya bazli tool triadi kaldirildi.
- Tool Z, J6 donme ekseni ve flans dis normali olan CAD +X yonune; tool Y J5 ekseni olan CAD +Y yonune eslendi.
- J6 donusunde X/Y'nin tool Z etrafinda donmesi saglandi ve cihaz goruntusuyle dogrulandi.
### 2026-09-02 - TCS Z ekseni kullanici yonelimi

- Kullanici tanimina gore mavi tool Z ekseni J6 donme eksenine dik olacak sekilde ayarlandi.
- TCS merkezi J6 flansinda ve tam eklem donusum zincirinde kaldi; J6 hareketinde koordinat takimi birlikte donuyor.
- ARM64 deploy ve cihaz ekran goruntusuyle dogrulandi.
### 2026-09-02 - Ust bar kalici durum gostergeleri

- PLC bagliyken dogrulanmis `true` servo feedback yoksa ENABLE artik kirmizi OFF gosteriyor; yalnizca PLC baglantisi yokken `---` kullaniliyor.
- AUTO/STOP/MAN gostergesi ham aygit degeri yerine son gecerli fiziksel anahtar konumunu saklayan `selectedOperatingMode` durumuna geri baglandi.
- STOP seciminin 15 saniye sonra kaybolmadigi cihaz ekran goruntusuyle dogrulandi.
