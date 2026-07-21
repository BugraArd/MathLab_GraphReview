%RUN_ALL_CAPTURES ALL0000..ALL0005 klasorlerindeki her CSV dosyasini kendi
% figuruyle ayri ayri ciziyor, dosya/figur isimlerini
% "Capture<Grup>_<Klasor>_<Kanal>" seklinde tutarak karsilastirmayi kolay
% hale getiriyor, sonunda da tek bir ozet tabloyu CSV olarak kaydediyor.
%
% Kullanimi basit: script'i MATLAB'de acip Run'a basmaniz yeterli, sadece
% baseDir degiskenini kendi klasor yolunuza gore guncellemeniz gerekiyor.

clear; clc; close all;

baseDir = 'C:\Users\ardaa\OneDrive\Desktop\Staj İşleri Tümü\Grafik Okuma';
outDir  = fullfile(baseDir, 'MATLAB_Analiz', 'Ciktilar');

% [Capture Grubu, Klasor, Kanal, CSV dosya adi]
% ALL0000 ve ALL0003 iki kanali birlikte iceren asil yakalamalar;
% ALL0001/ALL0002 ile ALL0004/ALL0005 ise ayni yakalamalarin tek kanal
% acik gorunen halleri - CSV verisi birebir ayni, sadece ekranda hangi
% kanalin gosterildigi degisiyor.
entries = {
    'A', 'ALL0000', 'CH1', 'F0000CH1.CSV';
    'A', 'ALL0000', 'CH2', 'F0000CH2.CSV';
    'A', 'ALL0001', 'CH1', 'F0001CH1.CSV';
    'A', 'ALL0002', 'CH2', 'F0002CH2.CSV';
    'B', 'ALL0003', 'CH1', 'F0003CH1.CSV';
    'B', 'ALL0003', 'CH2', 'F0003CH2.CSV';
    'B', 'ALL0004', 'CH1', 'F0004CH1.CSV';
    'B', 'ALL0005', 'CH2', 'F0005CH2.CSV';
};

colorCH1 = [0.1647 0.4706 0.8392];   % mavi  - CH1 (100X gerilim probu)
colorCH2 = [0.1059 0.6863 0.4784];   % yesil - CH2 (1X prob)

nRows = size(entries, 1);
Capture    = strings(nRows,1);
Klasor     = strings(nRows,1);
Kanal      = strings(nRows,1);
Dosya      = strings(nRows,1);
ZamanBolum_us = zeros(nRows,1);
OrnekAralik_ns = zeros(nRows,1);
ToplamSure_us  = zeros(nRows,1);
ProbeKat   = zeros(nRows,1);
Min        = zeros(nRows,1);
Maks       = zeros(nRows,1);
PikPik     = zeros(nRows,1);
Ortalama   = zeros(nRows,1);
RMS        = zeros(nRows,1);
Birim      = strings(nRows,1);
FigurAdi   = strings(nRows,1);

for i = 1:nRows
    grp     = entries{i,1};
    folder  = entries{i,2};
    ch      = entries{i,3};
    csvName = entries{i,4};
    fullPath = fullfile(baseDir, folder, csvName);

    [t, v, meta] = readTekCSV(fullPath);

    if strcmp(ch, 'CH1')
        color = colorCH1;
    else
        color = colorCH2;
    end

    tdivUs   = meta.HorizontalScale * 1e6;
    siNs     = meta.SampleInterval * 1e9;
    totalUs  = (t(end) - t(1)) * 1e6;
    probe    = meta.ProbeAtten;
    vdivStr  = sprintf('%.4g %s/div', meta.VerticalScale, meta.VerticalUnits);

    fileName = sprintf('Capture%s_%s_%s', grp, folder, ch);
    figTitle = sprintf('Capture %s  |  %s  |  %s  (%.4gX prob, %s, %.4g %cs/div)', ...
                        grp, folder, ch, probe, vdivStr, tdivUs, char(956));

    stats = plotScopeChannel(t, v, meta, figTitle, fileName, outDir, color);

    Capture(i)        = grp;
    Klasor(i)         = folder;
    Kanal(i)          = ch;
    Dosya(i)          = csvName;
    ZamanBolum_us(i)  = tdivUs;
    OrnekAralik_ns(i) = siNs;
    ToplamSure_us(i)  = totalUs;
    ProbeKat(i)       = probe;
    Min(i)            = stats.Min;
    Maks(i)           = stats.Maks;
    PikPik(i)         = stats.PikPik;
    Ortalama(i)       = stats.Ortalama;
    RMS(i)            = stats.RMS;
    Birim(i)          = stats.Birim;
    FigurAdi(i)       = fileName;

    fprintf('Islendi: %-10s %-20s -> %s.png / %s.fig\n', folder, csvName, fileName, fileName);
end

ozetTablo = table(Capture, Klasor, Kanal, Dosya, ZamanBolum_us, OrnekAralik_ns, ...
                   ToplamSure_us, ProbeKat, Min, Maks, PikPik, Ortalama, RMS, Birim, FigurAdi);

disp(ozetTablo);

if ~exist(outDir, 'dir')
    mkdir(outDir);
end
writetable(ozetTablo, fullfile(outDir, 'ozet_tablo.csv'));

fprintf('\nTum grafikler ve ozet_tablo.csv su klasore kaydedildi:\n  %s\n', outDir);
fprintf(['\nBir dogruluk kontrolu olarak: ayni "Capture" grubundaki klasorlerin\n' ...
         'ayni kanal icin Min/Maks/PikPik/Ortalama/RMS degerleri birebir ayni\n' ...
         'cikmali (mesela ALL0000 CH1 ile ALL0001 CH1). Bu da tek kanal acik\n' ...
         'gorunen ekran goruntulerinin aslinda ayni alttaki olcumu kullandigini\n' ...
         'dogrulamis oluyor.\n']);
