# SMB-Q6R - Teknik Kararlar

Yeni teknik kararlar en uste eklenir.

## 2026-12-16 - ACS Temel duzeni kullanici tercihine gore korunur

- Temel sekmede Yol hizi, Yol ivmesi, Yol yavaslamasi, Yol jerk ve maks eklem hareketi bulunur.
- Gelişmiş sekme eksen limit faktorlerini ve Halt yavaslamayi barindirir; faktorler 0 < deger <= 1 araliginda kalir.

## 2026-12-16 - ACS'de yol parametreleri gizlenmez

- ACS Temel eksen limit faktorlerini, Gelişmiş ise PLC'deki paylasilan yol hiz/ivme/yavaslama, jerk ve halt yavaslama alanlarini gosterir.
- Yol parametreleri eksen faktorleriyle karistirilmamasi icin "Yol" olarak etiketlenir ve genel [u] birimi kullanilir.
- MaxAngularDistance PLC baslangic degeri 45 derecedir; pendant uzerindeki 5 derece canli ayari uygulama/PLC restartindan sonra kalici degildir.

## 2026-12-16 - ACS jog ayarinda eksen faktorleri temel kontroldur

- CODESYS SMC_GroupJog2, ACS'de eksen dinamik limitleri ile VelFactor/AccFactor/JerkFactor'i ozellikle kritik sayar. Temel ACS ekrani bu faktorleri gosterir.
- Eksen limitleri ve surucu davranisi dogrulanmadan 0.2 faktorunun guvenli oldugu veya mutlak bir hiz/ivme ust siniri iddia edilmez.
- PLC varsayilanlari korunur; ekran duzenlemesi hareket parametresi yazmaz.
- Slider degeri yalniz PLC aboneliginden veya kullanici duzenlemesinden guncellenir; baslangic/binding degisiminde PLC'ye geri besleme olmaz.

## 2026-12-16 - ACS disinda 3D son poz onizlemesidir

- Kullanici tum koordinat modlarinda 3D gorunum istedi. Bagimsiz eksen verisi olmadigi icin ACS'de alinan son eklem acilari saklanir.
- MCS/WCS/TCS'de son ACS durusu gosterilir; henuz ACS verisi gelmediyse sematik sifir durusu kullanilir. Her iki halde de gorunum canli olmadigini belirtir.
- PLC CurrentPosition.v kartezyen degerleri 3D eklem acisi olarak kullanilmaz.

## 2026-12-16 - Koordinat verisi eklem acisi degildir

- `PLC_PRG.CurrentPosition.v`, `GroupJog2.CurrentPosition` cikisidir ve `iCoordSystem` secimine gore yorumlanir.
- ACS disinda bu alti deger eklem acisi olarak etiketlenmez veya 3D eklem modeline aktarilmaz.
- Tum modlarda gercek J1-J6 gostermek icin PLC tarafindan yayinlanan, koordinat seciminden bagimsiz gercek eksen pozisyonlari gerekir. Sembol adresleri dogrulanmadan tahmin edilmez.

## 2026-09-30 - Servo geri bildirimi canli PLC sembolunden okunur

- User service Qt 5.15.10 kutuphane/plugin/QML ve xcb_egl ortamlarini acik tanimlar; erken acilista XFCE ortam aktarimi gelmeden sistem Qt'sine dususu onler.
- Mevcut PLC'de PLC_PRG.pw.Status Good Boolean, MC_Power_0.Status ise BadNodeIdUnknown donuyor. ENABLE ve fiziksel servo LED'leri pw.Status kullanir; okunamayan deger OFF sayilmaz, UI --- gosterir.
- Matrix keypad ve rotary event aygitlari plugdev grubuna verilir; mevcut user service grubuyla reboot gerektirmeden erisim saglanir. Udev kurallari yeniden acilista izinleri korur.

## 2026-07-20 - Robot gorseli gercek meshleri ozel OpenGL ile cizer

- Baglam: Canvas geometrisi gercekci degildi; cihazda Qt3D/QtQuick3D modulleri bulunmuyor.
- Secenekler: Statik render, ek Qt3D kutuphaneleri dagitmak veya Qt Quick icinde hafif ozel OpenGL renderer.
- Karar: BSD lisansli ROS-Industrial M-6iB STL meshleri `QQuickFramebufferObject` ile cizilir.
- Sonuc: Ek runtime kutuphanesi olmadan gercek geometri, kamera kontrolu ve J1-J6 eklem hiyerarsisi calisir.
- Geri alma kosulu: Resmi M-6i CAD modeli edinilirse meshler ayni renderer arayuzu korunarak degistirilir.

## 2026-07-20 - Robot gorseli PLC'den bagimsiz veri arayuzu kullanir

- Baglam: Ana Sayfa gorseli istendi ancak PLC joint ve program sembolleri henuz kesinlesmedi.
- Secenekler: Tahmini PLC sembollerine baglanmak veya J1-J6/program verisi icin bagimsiz QML ozellikleri tanimlamak.
- Karar: FANUC M-6i gorseli ve program monitoru once bagimsiz arayuzle kuruldu; motor/surucu sistemi SMB olarak etiketlendi.
- Sonuc: PLC tarafi tamamlaninca goruntu duzeni degismeden yalnizca veri baglantilari eklenecek.
- Geri alma kosulu: Ogretme motoru farkli bir veri modeli gerektirirse arayuz ozellikleri adapter uzerinden donusturulecek.

## 2026-07-20 - Navigasyon icerigin uzerine acilir

- Baglam: 1280x800 pendant ekraninda sayfa alani korunmali ve menu her sayfadan erisilebilir olmali.
- Secenekler: Icerigi daraltan sabit yan panel veya icerigin uzerine acilan panel.
- Karar: Kapaliyken yalnizca menu dugmesini birakan, acikken icerigin uzerine gelen kaydirilabilir panel kullanildi.
- Sonuc: Sayfalar tam ekran alanini korur ve yeni ekranlar tek model listesine eklenebilir.
- Geri alma kosulu: Operator testinde bindirme kritik kontrolleri engellerse daralan sabit panel degerlendirilir.

## 2026-07-17 - Starter kit mevcut hafizayla birlestirildi

- Baglam: Projede zaten ayrintili `.ai` belgeleri ve proje-ozel `CLAUDE.md` vardi.
- Secenekler: Mevcut dosyalari ezmek veya yalnizca eksik kisa-hafiza katmanini eklemek.
- Karar: Kurucu `-Force` olmadan calistirildi; yeni dosyalar mevcut belgelere referans verecek sekilde uyarlandi.
- Sonuc: Proje bilgisi korunurken `SESSION_BRIEF` tabanli dusuk-token oturum girisi eklendi.
- Geri alma kosulu: Yeni protokol ajan is akisini bozarsa hook kaldirilip eski baslangic sirasi kullanilir.

## Karar Kaydi Sablonu

### YYYY-MM-DD - Karar basligi

- Baglam: TODO
- Secenekler: TODO
- Karar: TODO
- Sonuc: TODO
- Geri alma kosulu: TODO


## 2026-07-20 - Robot CAD verisi ekranda optimize mesh olarak tutulur

- Baglam: STEP montaji dogrudan Qt 5.12/OpenGL ES goruntuleyici tarafindan okunamiyor ve panelde akici calismasi gerekiyor.
- Secenekler: STEP'i calisma aninda donusturmek veya build oncesi ekran-odakli STL parcalarina cevirmek.
- Karar: STEP, tekrar kullanilabilir FreeCAD betigiyle 20 sadeletirilmis STL parcaya donusturulup QRC icine alindi.
- Sonuc: Harici CAD kutuphanesi gerektirmeden ayrintili model panelde goruntuleniyor; kaynak STEP degisirse ayni betikle yeniden uretilebilir.
- Geri alma kosulu: Eklem bazli kesin kinematik veya CAD yuzey renkleri gerekirse STEP montaj agacini koruyan glTF/DAE donusum hattina gecilir.
