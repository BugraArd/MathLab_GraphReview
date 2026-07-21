function [t, v, meta] = readTekCSV(filename)
%READTEKCSV Osiloskoptan (Tektronix) export edilen CSV dosyasini okuyup
%zaman/genlik verisini ve basliktaki bilgileri cikartir.
%
%   [t, v, meta] = readTekCSV(filename)
%
%   t    - zaman degerleri, saniye cinsinden (sutun vektoru)
%   v    - olculen genlik, CSV'de hangi birimdeyse o sekilde (sutun vektoru)
%   meta - Record Length, Sample Interval, Source, Vertical/Horizontal
%          Scale, Probe Atten gibi basliktaki her seyin toplandigi struct
%
%   Once satir satir fgetl ile okuyordum ama dosya sayisi artinca (mesela
%   80-100 dosyayi ust uste okurken) fark edilir sekilde yavasliyordu.
%   textscan ile tek seferde okumaya gectim, performans farki epey ciddi.

    fid = fopen(filename, 'r');
    if fid == -1
        error('readTekCSV:acilamadi', 'Dosya acilamadi: %s', filename);
    end

    raw = textscan(fid, '%s%s%s%f%f', 'Delimiter', ',', ...
                   'MultipleDelimsAsOne', false, 'CollectOutput', false);
    fclose(fid);

    labels  = raw{1};
    valStrs = raw{2};
    t = raw{4};
    v = raw{5};

    % basliktaki metin satirlarinda zaman/deger sutunlari bos oldugu icin
    % NaN olarak geliyor, gercek veri olmayan bu satirlari burada eliyoruz
    gecerli = ~isnan(t) & ~isnan(v);
    t = t(gecerli);
    v = v(gecerli);

    meta = struct();
    for i = 1:numel(labels)
        lbl = strtrim(labels{i});
        if isempty(lbl)
            continue;
        end
        fieldName = matlab.lang.makeValidName(lbl);
        numVal = str2double(valStrs{i});
        if isnan(numVal)
            meta.(fieldName) = strtrim(valStrs{i});
        else
            meta.(fieldName) = numVal;
        end
    end
end
