%KARSILASTIR_CALISTIR Karsilastirmak istediginiz CSV dosyalarini secip bu
% script'i calistirin, gerisini karsilastirCSV halleder. 2 dosya da 100
% dosya da olsa fark etmiyor.
%
% En kolay yol: asagida "yontem = 'dialog'" olarak birakip F5'e basin.
% Acilan Windows Explorer penceresinden CSV dosyalarinizi secersiniz -
% birden fazla dosya secmek icin CTRL veya SHIFT'e basili tutup tiklamaniz
% yeterli. "Ac"a bastiginizda dosya yolunu elle yazmadan direkt grafik
% acilir.
%
% Eger belirli bir sirayi zorlamak istiyorsaniz, farkli klasorlerden ozel
% bir karisim secmek istiyorsaniz ya da bu script'i her seferinde tikla-
% secmeden otomatik calisacak sekilde birakmak istiyorsaniz, "yontem =
% 'manuel'" yapip asagidaki listeye yollari elle yazabilirsiniz.
%
% Hangi yolu secerseniz secin: grafigin uzerinde fareyi gezdirdikce
% alttaki tabloda tum dosyalarin o andaki degeri canli guncelleniyor, sag
% taraftaki panelden de istediginiz seriyi (kutucugunu kaldirarak) gecici
% olarak gizleyebiliyorsunuz.

clear; clc; close all;

baseDir = 'C:\Users\ardaa\OneDrive\Desktop\Staj İşleri Tümü\Grafik Okuma';

% 'dialog' -> Explorer penceresinden tikla-sec (kolay yol, onerilen)
% 'manuel' -> asagidaki listeye path yazarak kendiniz belirlersiniz
yontem = 'dialog';

if strcmpi(yontem, 'dialog')
    % Explorer penceresi burada aciliyor, CTRL/SHIFT ile coklu secim yapabilirsiniz
    [dosyaAdlari, klasorYolu] = uigetfile({'*.csv;*.CSV', 'CSV Dosyalari (*.csv)'}, ...
        'Karsilastirilacak CSV dosyalarini secin (CTRL veya SHIFT ile coklu secim)', ...
        baseDir, 'MultiSelect', 'on');

    if isequal(dosyaAdlari, 0)
        error('karsilastir_calistir:dosyaSecilmedi', 'Dosya secilmedi, islem iptal edildi.');
    end
    if ischar(dosyaAdlari)
        dosyaAdlari = {dosyaAdlari};   % tek dosya secilirse hucre dizisine ceviriyoruz
    end

    dosyalar  = fullfile(klasorYolu, dosyaAdlari(:));
    etiketler = {};   % isimler otomatik olarak klasor adi + dosya adindan uretiliyor

else
    % manuel liste - yollari asagidaki gibi ekleyin, 100 dosyaya kadar buyuyebilir
    dosyalar = {
        fullfile(baseDir, 'ALL0000', 'F0000CH1.CSV')
        fullfile(baseDir, 'ALL0003', 'F0003CH1.CSV')
        % fullfile(baseDir, 'ALL0000', 'F0000CH2.CSV')
        % fullfile(baseDir, 'ALL0001', 'F0001CH1.CSV')
        % ... istediginiz kadar ekleyin ...
    };

    etiketler = {
        'ALL0000 - CH1 (10us/div)'
        'ALL0003 - CH1 (2.5us/div)'
    };
    % etiketler = {};   % bos birakirsaniz isimler otomatik uretilir
end

karsilastirCSV(dosyalar, etiketler);
