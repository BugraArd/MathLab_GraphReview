# MathLab_GraphReview

Osiloskoptan cikan CSV kayitlarini (Tektronix formati) MATLAB'de okuyup
karsilastirmak icin yazdigim kucuk bir arac seti. Amac, birden fazla
olcumu ayni pencerede ust uste gorup, fareyi grafik uzerinde gezdirdiginde
her serinin o andaki degerini ayni anda gorebilmek.

## Neler var

- **karsilastir_calistir.m** - calistirmaniz gereken dosya. Bir dialog
  penceresi acilir, CSV dosyalarinizi secersiniz (2 tane de secebilirsiniz,
  100 tane de), gerisini kendisi halleder.
- **karsilastirCSV.m** - asil is mantigi burada. Dosyalari okur, farkli
  buyuklukteki sinyalleri otomatik ayri panellere ayirir, fare hareketinde
  canli tabloyu gunceller, her seriyi tek tek gosterip gizleyebileceginiz
  bir panel sunar.
- **readTekCSV.m** - Tektronix CSV export formatini okuyan yardimci
  fonksiyon (textscan ile hizli okuma).
- **plotScopeChannel.m** / **run_all_captures.m** - tek tek kanallari ayri
  ayri figurlerde inceleyip standart isimlerle kaydetmek istediginizde
  kullanabileceginiz eski/alternatif akis.

## Nasil kullanilir

1. `karsilastir_calistir.m` dosyasini MATLAB'de acin.
2. Icindeki `baseDir` degiskenini kendi klasor yolunuzla degistirin.
3. F5'e basin. Acilan pencereden karsilastirmak istediginiz CSV
   dosyalarini secin (CTRL/SHIFT ile birden fazla secebilirsiniz).
4. Grafigin uzerinde fareyi gezdirin - alttaki tabloda tum dosyalarin o
   andaki degeri anlik guncellenir. Sag taraftaki panelden istediginiz
   seriyi kutucugunu kaldirarak gecici olarak gizleyebilirsiniz.

Farkli sirayla veya otomatik calisacak sekilde kullanmak isterseniz
`karsilastir_calistir.m` icindeki `yontem` degiskenini `'manuel'` yapip
dosya yollarini elle de yazabilirsiniz.

## Gereksinimler

Standart MATLAB (ek bir toolbox gerekmiyor). Makul yeni bir surum
oneriyorum, ozellikle goster/gizle panelindeki kaydirma ozelligi icin.

## Not

Bu projeyi gelistirirken Claude'dan (Anthropic) yardim aldim, ozellikle
performans ve arayuz kismindaki bazi noktalarda.

— BugraArd (R00kie_RealG)
