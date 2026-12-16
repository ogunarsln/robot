# PLC

PLC ile ilgili her sey bu klasordedir.

Yeni PLC calismalari ve dosyalari bu agacin uygun alt klasorune eklenir;
proje kokune PLC kaynak dosyasi eklenmez.

- `backend/`: open62541 tabanli OPC UA istemcisi.
- `Projects/Robotics_Jogging_2.project`: Kullanici tarafindan guncel oldugu dogrulanan 6DOF CODESYS projesi. Bundan sonraki PLC proje duzenlemeleri bu kopyada yapilir.
- `symbols/`: Git ile izlenen PLC sembol manifesti.
- `generated/`: Manifestten uretilen C++ bindingleri; Git'e alinmaz.
- `tools/symbol-picker/`: PLC sembol kesif ve secim araci.
- `scripts/`: Sembol uretimi, picker ve PLC ag ayarlari.

Sembol bindinglerini yenilemek icin proje kokunden:

```bash
PLC/scripts/regen-symbols.sh
```
