# SESSION_BRIEF - Son guncelleme: 2026-07-17

> Bu dosya AI protokolunun birincil giris noktasidir.
> Her anlamli kod degisikliginden sonra guncellenir. 40 satiri gecirme.

## Aktif Durum

2026-12-16: Fiziksel jog tusu basili tutulurken Linux EV_KEY value=2 auto-repeat olayi yanlislikla release sayiliyordu; MatrixKeysMonitor tekrar olaylarini yok sayacak sekilde duzeltildi. ARM64 build ve pendant deploy basarili; servis active, 0 restart, OPC UA Activated. Fiziksel jog hareket testi yapilmadi. PLC tarafindaki SMC_GroupJog2 MaxAngularDistance=5 derece de tek basista erisilebilecek acisal mesafeyi sinirlar; surekli hareket beklentisi icin ayri degerlendirme gerekir.

2026-12-16: Kullanici ACS'de yol hiz/ivme/yavaslama/jerk alanlarinin Temel'de kalmasini istedi. Temel sekme bu dort yol parametresi ve maks eklem hareketini gosterir; Gelişmiş sekme hiz/ivme/jerk faktorleri ve halt yavaslamayi gosterir. ARM64 build, cihaz deploy, her iki sekmenin ekran goruntusu ve servis active dogrulandi. Hareket komutu verilmedi; canli maks eklem hareketi 5 derece.

2026-12-16: ACS Gelişmiş ekraninda eski Yol hizi/ivmesi/yavaslamasi, Yol jerk ve Halt yavaslama erisimi geri geldi; temel ekranda eksen faktorleri kaldi. Cihazda build/deploy ve ekran goruntusu dogrulandi. Uygulama restart sonrasi MaxAngularDistance PLC varsayilani 45 dereceye dondu; canli deger tekrar 5 dereceye ayarlandi. Kalici varsayilan PLC projesinde henuz degistirilmedi, PLC hareket komutu verilmedi.

2026-12-16: ACS JOG temel parametreleri eksen hiz/ivme/jerk faktorleri ve maks eklem hareketi olarak duzenlendi; yaniltici mm/s etiketleri ACS temel ekrandan kaldirildi. Faktor girislerinde sifir engellendi (0.01..1). Slider value degisim geri beslemesi kaldirildi; ilk deployde ekranda beliren 1.00/360 degerleri onceki 0.20/5.0'a geri alindi ve sayfa yeniden acilarak korundugu dogrulandi. PLC jog hareket komutu verilmedi. Eksen bazli dinamik limitler henuz dogrulanmadi.

2026-12-16: Tum koordinat modlarinda 3D gorunum tekrar acildi. ACS'de canli eklem pozisyonu kullanilir; diger modlarda son bilinen ACS durusu (yoksa sematik sifir durusu) "canli degil" etiketiyle gosterilir. Kartezyen degerler eklem acisi olarak kullanilmaz. Tum modlarda canli 3D icin PLC'den bagimsiz alti eksen pozisyonu gereklidir.

2026-12-16: Koordinat sistemi gorunumu duzeltildi: ACS'de J1-J6 derece, MCS/WCS/TCS'de X/Y/Z mm ve A/B/C derece gosterilir. ACS disinda CurrentPosition.v 3D eklem acisi olarak kullanilmaz; canli veri gelene kadar --- gosterilir. ARM64 build ve pendant deploy basarili; dort mod ekran goruntuleri, aktif servis ve OPC UA baglantisi dogrulandi. Gercek eklem acilarini her modda gormek icin PLC'nin alti gercek eksen pozisyonunu OPC UA ile yayinlamasi ve ayri abonelik gerekir.

2026-12-16: Kullanici 6DOF_Kin_Robot_23072026/Robotics_Jogging_2.project dosyasini guncel PLC projesi olarak dogruladi. PLC/Projects/Robotics_Jogging_2.project altina kopyalandi; SHA-256 ayniligi dogrulandi. Yalnizca dosya arsivleme yapildigi icin build/cihaz testi calistirilmadi.

Kullanici tercihi (2026-09-30): Her tamamlanan proje guncellemesini dogrulama sonrasi commit ve push ile https://github.com/ogunarsln/robot.git reposuna kaydet; yeniden onay isteme. Ayrinti: .ai/RULES.md GitHub Kaydi.

**Faz 2 - PLC haberlesmesi (aktif, kismen tamamlandi)**

Qt Quick pendant uygulamasi, donanim diagnostigi ve OPC UA temel istemcisi mevcut.
Gercek cihaz algilamasi tekil donanim izinlerinden ayrildi; cihaz 1280x800 kiosk acilir.
Proje kaynaklari iki ana alana ayrildi: `PLC/` ve `Ekran/`.
VS Code Explorer gunluk calismada yalnizca `PLC` ve `Ekran` alanlarini gosterir.
Acilista Ana Sayfa gelir; tum ekranlardan erisilen kaydirilabilir sol navigasyon mevcuttur.
Eski donanim/PLC diagnostik arayuzu `Teach Ekran` sayfasina tasindi.
Ana Sayfa solda aktif ogretme programi monitoru, sagda gercek STL meshli etkilesimli robot modeli gosterir.

## Siradaki Gorevler

- [ ] Namespace URI -> runtime index cozumlemesini ekle.
- [ ] Pendant/PLC heartbeat ve reconnect mekanizmasini ekle.
- [ ] Fiziksel jog ve mode switch sinyallerini PLC'ye aktar.

## Son Build/Test

2026-09-30 son dogrulama: yeniden acilis disaridan gerceklesti; uygulama otomatik basladi, udev izinleri korundu ve PLC reconnect basarili. Servis Qt 5.15.10/xcb_egl ortamiyla sabitlendi (restart sonrasi GL hatasi yok). Son ekran ENABLE ON ve canli J1-J6 (-25.3,-1.6,20.8,-7.4,14.0,-6.6 derece) gosteriyor. Mod konumu ilk frame bekliyor; fiziksel mod/tus/deadman gecis testi yapilmadi.
2026-09-30 ARM64 RelWithDebInfo build/deploy basarili; pendant 192.168.1.245, PLC 192.168.1.2:4840. smb-q6r user servisi enabled/active, tek surec ve 0 restart. Donanim izinleri kalici udev ile duzeltildi; tum aygitlar gercek modda acildi, backlight ayni-deger yazma testi basarili. Servo feedback PLC_PRG.pw.Status canli okumayla dogrulandi (once TRUE, son okumada FALSE); CurrentPosition.v ve iCoordSystem Good. Mod anahtarindan ilk frame gelmedi; fiziksel mod/tus/deadman gecis testi ve reboot testi yapilmadi.
2026-09-02 PLC bagliyken dogrulanmis servo feedback yoksa ENABLE OFF gosteriliyor; ust mod seridi son gecerli fiziksel konumu kalici tutuyor. ARM64 deploy ve 15 sn ekran testi basarili.
2026-09-02 kullanici tanimina gore TCS Z ekseni J6 donme eksenine dik yapildi; J6 ile birlikte donmesi korunarak ARM64 deploy ve cihaz goruntusuyle dogrulandi.
2026-09-02 TCS eksenleri RoboDK benzeri daha uzun/kalin hale getirildi ve bilek meshinde kaybolmamasi icin on planda cizildi; ARM64 deploy ve cihaz goruntusuyle dogrulandi.
2026-09-02 TCS orijini RoboDK referansindaki gibi J6/son flans merkezine tasindi; J1-J6 donusum zinciri korunarak ARM64 deploy ve cihaz ekran goruntusuyle dogrulandi.
2026-09-02 TCS seciminde robot uc flansina bagli hareketli X/Y/Z eksen takimi eklendi; ARM64 build/deploy ve cihaz ekran goruntusuyle dogrulandi.
2026-09-02 yanlis pozitif ENABLE giderildi: `tServoEnable.Q` komut gecikme biti kaldirildi; gercek MC_Power feedback yoksa ust bar guvenli `ENABLE ---` gosteriyor. ARM64 deploy dogrulandi; yeni PLC programinda `MC_Power_0.Status` su an BadNodeIdInvalid.
2026-09-02 yeni pendant donanim izinleri/udev kuruldu; ortak ust bardaki AUTO/STOP/MAN gostergesi fiziksel `diag.mode` degerine dogrudan baglandi, ARM64 RelWithDebInfo build/deploy ve OPC UA Activated smoke testi basarili.
2026-07-21 `ENABLE ---` kok nedeni giderildi: pendant 192.168.0.245/24 PLC aliasi kalici geri getirildi, uygulama 192.168.0.2:4840'a otomatik baglaniyor; OPC UA SessionState Activated dogrulandi.
2026-07-21 tum sayfalarda ortak kompakt PLC motor ENABLE ve fiziksel AUTO/STOP/MANUAL ust durumlari eklendi; ARM64 build/deploy ve cihaz servis smoke testi basarili.
2026-07-21 sag ust `...` dugmeli, 5 sn otomatik kapanan bos arac paneli eklendi; ARM64 build ve 192.168.1.245 cihaz deploy/smoke testi basarili.
2026-07-20 navigasyon degisikligi Docker Qt 5.12.8 ARM64 build ile dogrulandi.
Guncel binary 192.168.1.245 cihazina deploy edildi ve pendant kiosk acilisi basarili.
ARM64 RelWithDebInfo build ve deadman deploy testi basarili.
`/dev/buttonstop` canli okumada `10000000` (S1=1, S2=0) verdi.
Backlight sysfs yazma izni 0664 olarak duzeltildi; 65/100 testi basarili.
X11 pencere geometrisi 1280x800+0+0 olarak dogrulandi.
Cihaz udev izinleri kuruldu; LED, switch, buzzer, backlight ve matrix-key gercek aygitlari aciliyor.

## Son Degisiklikler

- 2026-09-30 - Eski MC_Power_0.Status yerine pw.Status; bilinmeyen servo verisi ENABLE ---; ilk fiziksel mod bilinmiyorsa STOP varsayimi kaldirildi. Matrix/rotary plugdev udev izinleri eklendi.
- 2026-09-02 - ENABLE bilinmiyor yerine bagli durumda OFF oldu; AUTO/STOP/MAN son gecerli anahtar konumunu koruyor.
- 2026-09-02 - Kullanici tercihiyle TCS Z, J6 donme eksenine paralel yerine dik olacak sekilde ayarlandi.
- 2026-09-02 - TCS dunya bazindan ayrildi; Z ekseni J6 donme/flans normaliyle fiziksel olarak hizalandi.
- 2026-09-02 - TCS ok olcegi buyutuldu; ozellikle Z ekseninin flans icinde kaybolmasi foreground cizimle engellendi.
- 2026-09-02 - TCS koordinat baslangici ucun onundaki ofsetten J6 flans merkezine alindi.
- 2026-09-02 - TCS modunda uc islevciye eklem zinciriyle bagli kirmizi X, yesil Y ve mavi Z eksenleri eklendi.
- 2026-09-02 - Ust ENABLE gostergesi talep-zamanlayici bitinden ayrildi; gercek surucu feedback bulunmadiginda ON yerine bilinmiyor gosteriyor.
- 2026-09-02 - Ortak ust bardaki AUTO/STOP/MAN durumu ara QML kopyasi yerine fiziksel mod anahtarina dogrudan baglandi.
- 2026-07-21 - PLC ag aliasi netplan'a geri eklendi ve ortak kabuk acilisinda otomatik OPC UA baglantisi baslatildi.
- 2026-07-21 - Ortak ust cubuga `GVL.Enable` canli PLC gostergesi ile fiziksel AUTO/STOP/MANUAL segmentleri eklendi.
- 2026-07-21 - Ust cubugun sagina `...` dugmesi ve soldaki navigasyonla ayni davranista bos sag arac paneli eklendi.
- 2026-07-20 - Alarm seridi 560x34 kompakt hale getirildi; sahne ok tuslari kamera acisindan bagimsiz ekran yonlerine duzeltildi.
- 2026-07-20 - Ana Sayfa ust PLC/mod rozetleri kaldirildi; oncelikli kayan alarm event seridi ve deadman hareket engelleme alarmi eklendi.
- 2026-07-20 - Aktif Programlar koyu baslik seridine alindi; program secimi, Calistir/Durdur ekran simulasyonu, satir ilerleme ve robot J1 hareketi eklendi.
- 2026-07-20 - Navigasyon toolbar'ina 5 sn etkilesimsizlikte otomatik kapanma eklendi; aktif program scrollbar'i 8 px koyu mavi yapildi.
- 2026-07-20 - Aktif Programlar karti 170 px'e kucultuldu; program ve komut listelerine dikey kaydirma gostergeleri eklendi.
- 2026-07-20 - Ana Sayfaya secilebilir aktif program listesi eklendi, program monitoru kucultuldu ve 3D sahne icin dort yonlu zemin tasima kontrolu eklendi.
- 2026-07-20 - Robot zemin izgarasina kirmizi X, yesil Y ve mavi Z yazili, konik ok uclu koordinat eksenleri eklendi.
- 2026-07-20 - Ana Sayfada program SATIR/KOMUT ve BEKLEMEDE alanlari ile robot ust durum/sifirlama seridi kaldirildi.
- 2026-07-20 - Ana Sayfa kalici Loader'a alindi; sayfa donuslerinde 3D CAD meshleri yeniden kurulmadigi icin gecis gecikmesi kaldirildi.
- 2026-07-20 - Cihaza enabled user systemd smb-q6r.service kuruldu; enerji/acilis sonrasi UI otomatik basliyor ve cokmede 2 sn sonra yeniden aciliyor.
- 2026-07-20 - JOG sol altina Hiz, Ivme, Yavaslama, Maks Dogrusal ve Maks Acisal Mesafe icin kompakt slider/deger paneli eklendi.
- 2026-07-20 - JOG sol panelindeki tekrar eden KARTEZYEN JOG baslik seridi kaldirildi; buton gruplari yukariya tasindi.
- 2026-07-20 - Ana Sayfa ve JOG ayri 3D renderer'lari tek kalici NavigationShell RobotVisualizer olarak birlestirildi; iki yonlu gecis 0.3 sn icinde hazir dogrulandi.
- 2026-07-20 - JOG sol kolonuna X/Y/Z ve A/B/C eksi-arti basili tutma butonlari eklendi; koordinat rozeti secimle senkron.
- 2026-07-20 - Kullanici duzeltmesiyle JOG 3D renderi Ana Sayfa ile ayni sag kolona tasindi; sol alan gelecek kontroller icin bos.
- 2026-07-20 - JOG 3D renderi ve koordinat secicisi sol %53 kolona daraltildi; sag alan gelecek JOG kontrolleri icin bos birakildi.
- 2026-07-20 - Ana Sayfa robotunun altina ACS/MCS/WCS/TCS secicisi eklendi; JOG sayfasi ayni 3D render ve ortak koordinat secimiyle olusturuldu.
- 2026-07-20 - Parmak birakinca tek render kullaniciya tepkisiz geldigi icin 125 ms aralikli canli kamera onizlemesine gecildi; son konum birakmada kesinlestiriliyor.
- 2026-07-20 - 3D CPU optimizasyonunda MSAA kapatildi, 120167 ucgenlik CAD 31782 ucgen LOD'a indirildi ve kamera parmak birakilinca tek render yapiyor; surukleme CPU tepe yuku ~%235'ten ~%27'ye indi.
- 2026-07-20 - Kullanici tercihiyle CPU/GPU/RAM gostergesi toolbar durumundan ayrildi; toolbar acikken de surekli gorunuyor ve ornekliyor.
- 2026-07-20 - Teach Ekran ust donanim durum LED satiri ile HARDWARE/PLC CONSOLE sekme cubugu kaldirildi; donanim panelleri yukariya genisletildi.
- 2026-07-20 - Toolbar kapaliyken dikey sayfa ikonlari gizlendi; acilinca aktif sayfanin mavi secimi korunuyor.
- 2026-07-20 - Teach Ekran icindeki SMB-Q6R Hardware Mapping ve Device Code metin blogu kaldirildi; durum LED'leri korundu.
- 2026-07-20 - Toolbar acikken metrik ornekleme/render durduruldu ve saydam animasyonlar kaldirildi; acik durumda surec CPU yuku %0 olarak dogrulandi.
- 2026-07-20 - Sayfa adi ve alarm event cubugu NavigationShell ortak ust alanina tasindi; tum ekranlarda kalici hale getirildi.
- 2026-07-20 - Tum sayfalarda gorunen gecici alt performans gostergesi eklendi; CPU, Mali GPU ve RAM yuku cihazdan saniyede bir okunuyor.
- 2026-07-20 - 3D goruntuleyicinin bos yere surekli render dongusu kaldirildi; sayfa seciminde menu acik kaliyor ve yalnizca menu disina dokununca kapaniyor.
- 2026-07-20 - Navigasyon yazilari/ikonlari buyutuldu; ayni Placeholder sayfalari arasindaki baslik senkronu ve menu disina dokunarak kapatma duzeltildi.
- 2026-07-20 - Tum sari tasiyici CAD parcalari geri getirildi; yalnizca kirmizi kutular ve siyah alt/ust kablo muhafazalari gizlendi.
- 2026-07-20 - Tabana perspektif izgara ve taban-orijinli sabit kamera eklendi.
- 2026-07-20 - M-20iA/35M STEP montaji 20 optimize STL parcaya donusturuldu; orijinal sari/grafit/kirmizi renk duzeniyle ana ekrana yerlestirildi.
- 2026-07-20 - Gorunen motorlar J1-J3 taban/omuz grubuna tasindi; J1 1.5 kW, J2/J3 1 kW olcekleri tanimlandi.
- 2026-07-20 - Robot meshi referansa yaklastirildi; yumusak metal yuzey, dis motor govdeleri ve SMB kirmizi kapaklari eklendi.
- 2026-07-20 - ROS-Industrial M-6iB STL meshleriyle OpenGL J1-J6 goruntuleyici eklendi; acik arka planla cihaza deploy edildi.
- 2026-07-20 - Statik robot renderi kaldirildi; SMB kirmizi/grafit renkli hareketli model geri getirildi.
- 2026-07-20 - Gercekci robot gorseline dokunarak tasima, yakinlastirma ve sifirlama eklendi.
- 2026-07-20 - Robot panelindeki model yazisi kaldirildi ve cizgisel gorsel gercekci render ile degistirildi.
- 2026-07-20 - Ana Sayfa aktif program takibi ve FANUC M-6i/SMB robot gorseli olarak ikiye ayrildi.
- 2026-07-20 - Acilir/kapanir, dikey kaydirilabilir sol navigasyon ve dokuz ekran sayfasi eklendi.
- 2026-07-20 - Mevcut donanim/PLC arayuzu `Teach Ekran` altina alindi; acilis sayfasi Ana Sayfa yapildi.
- 2026-07-17 - `/dev/buttonstop` icin bagimsiz 50 ms deadman yoklamasi ve degisim logu eklendi.
- 2026-07-17 - Deadman QML gostergeleri DiagnosticsModel ozelliklerine dogrudan baglandi.
- 2026-07-17 - Mode switch Auto/Manual/Stop gostergeleri modele dogrudan baglandi ve log eklendi.
- 2026-07-17 - Cihaz backlight udev kurali kalici yazma izni verecek sekilde duzeltildi.
- 2026-07-17 - LED ekran durumu modele dogrudan baglandi ve port komut loglari eklendi.
- 2026-07-17 - Proje agaci `PLC/` ve `Ekran/` ana klasorlerine ayrildi.
- 2026-07-17 - Pendant ekraninin izin hatasinda 1600x1000 simulator acmasi duzeltildi.
- 2026-07-17 - AI starter kit mevcut proje hafizasiyla birlestirildi.
- 2026-06-02 - OPC UA bootstrap ve Faz 1.5 kapatildi.

## Kisa Notlar

- Oturum basinda sadece bu dosya okunur.
- Detay gerekiyorsa `RULES.md`, `PROJECT_MEMORY.md` veya `DECISIONS.md` ihtiyac aninda okunur.


