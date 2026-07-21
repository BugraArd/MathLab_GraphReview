function karsilastirCSV(dosyalar, etiketler)
%KARSILASTIRCSV Birden fazla osiloskop CSV dosyasini ayni pencerede ust
%uste gosterip karsilastirmaniza yariyor. 2 dosya da versen 100 dosya da
%versen ayni fonksiyon calisir, ekstra bir sey yapmaniza gerek yok.
%
%   karsilastirCSV(dosyalar)
%   karsilastirCSV(dosyalar, etiketler)
%
%   dosyalar  hucre dizisi olmali, her satirda bir CSV'nin tam dosya
%             yolu. Tek yapmaniz gereken bu listeye yollari eklemek.
%   etiketler istege bagli - grafikte/tabloda gorunecek isimleri
%             belirler. Bos gecerseniz klasor adi + dosya adindan kendisi
%             bir isim uydurur, hep doldurmak zorunda degilsiniz.
%
%   Birkac onemli nokta:
%   Farkli dikey birimler (mesela V ile mV) ayni panelde gosterilirse
%   biri digerinin yaninda duz cizgi gibi kalir, bu yuzden buyuklugu
%   farkli olan seriler otomatik olarak ayri panellere bolunuyor. Butun
%   paneller ayni zaman eksenini paylasiyor, yani fareyi nereye goturursen
%   goturur tum seriler o andaki degerini canli tabloda gosteriyor.
%   Okuma tarafinda satir satir degil topluca (textscan) okuyoruz, fare
%   hareketinde de her seri icin en yakin noktayi bulmak gerekiyorsa
%   mumkun oldugunda direkt hesapliyoruz - boylece dosya sayisi 100'e
%   ciksa bile arayuz kasmiyor.

    if nargin < 2 || isempty(etiketler)
        etiketler = {};
    end

    n = numel(dosyalar);
    if n < 1
        error('karsilastirCSV:bosListe', 'En az bir CSV dosyasi belirtin.');
    end

    % once butun dosyalari sirayla okuyup bellege aliyoruz
    fprintf('%d dosya okunuyor...\n', n);
    zamanHucre  = cell(n,1);   % her biri: sutun vektoru, mikrosaniye
    degerHucre  = cell(n,1);   % her biri: sutun vektoru, CSV biriminde
    isim  = strings(n,1);
    birim = strings(n,1);
    t0Vec = zeros(n,1);
    dtVec = zeros(n,1);
    nVec  = zeros(n,1);
    esitAralikli = false(n,1);

    okumaSaati = tic;
    for i = 1:n
        [t, v, meta] = readTekCSV(dosyalar{i});
        if isempty(t)
            warning('karsilastirCSV:bosVeri', '%s dosyasinda veri bulunamadi, atlaniyor.', dosyalar{i});
        end
        tus = t * 1e6;
        zamanHucre{i} = tus;
        degerHucre{i} = v;

        if isfield(meta, 'VerticalUnits') && ~isempty(meta.VerticalUnits)
            birim(i) = string(meta.VerticalUnits);
        else
            birim(i) = "birim?";
        end

        if numel(etiketler) >= i && ~isempty(etiketler{i})
            isim(i) = string(etiketler{i});
        else
            [klasorYolu, dosyaAdi] = fileparts(dosyalar{i});
            [~, klasorAdi] = fileparts(klasorYolu);
            if strlength(klasorAdi) > 0
                isim(i) = string(klasorAdi) + " / " + string(dosyaAdi);
            else
                isim(i) = string(dosyaAdi);
            end
        end

        nVec(i) = numel(tus);
        if nVec(i) >= 2
            t0Vec(i) = tus(1);
            dtVec(i) = tus(2) - tus(1);
            fark = diff(tus);
            esitAralikli(i) = all(abs(fark - dtVec(i)) < max(abs(dtVec(i)), eps) * 1e-3);
        end
    end
    fprintf('Okuma tamamlandi: %d dosya, %.3f sn.\n', n, toc(okumaSaati));

    % seriyi hangi panelde gosterecegimize burada karar veriyoruz.
    % Dikkat: CSV basliginda CH1 ve CH2 gibi iki farkli kanal da
    % "Vertical Units = V" yazabiliyor, ama biri yuzlerce Volt, digeri
    % binde bir Volt seviyesinde olabiliyor. Sadece birim yazisina
    % bakarak gruplarsak kucuk genlikli seri buyugun yaninda duz bir
    % cizgi gibi kalip okunmaz hale geliyor - bunu denerken fark ettim.
    % O yuzden gruplamayi pik-pik genligin ondalik mertebesine (log10)
    % gore yapiyorum: mertebeler arasi fark ~20 katindan fazlaysa ayri
    % panele bolunuyor.
    pkpk = nan(n, 1);
    for i = 1:n
        if ~isempty(degerHucre{i})
            pkpk(i) = max(degerHucre{i}) - min(degerHucre{i});
        end
    end
    tabanFloor = 1e-9;
    logMag = log10(max(pkpk, tabanFloor));

    esikDeger = 1.3;  % log10 biriminde esik degeri, kabaca 20 kat farka denk gelir
    grupNo = ones(n, 1);
    gecerliIdx = find(~isnan(logMag));
    if ~isempty(gecerliIdx)
        [siraliMag, siraSirasi] = sort(logMag(gecerliIdx));
        siraliIdx = gecerliIdx(siraSirasi);
        mevcutGrup = 1;
        grupNo(siraliIdx(1)) = mevcutGrup;
        for k = 2:numel(siraliIdx)
            if (siraliMag(k) - siraliMag(k-1)) > esikDeger
                mevcutGrup = mevcutGrup + 1;
            end
            grupNo(siraliIdx(k)) = mevcutGrup;
        end
        nGrup = mevcutGrup;
    else
        nGrup = 1;
    end

    grupBirimEtiket = strings(nGrup, 1);
    for g = 1:nGrup
        buGrupBirimler = unique(birim(grupNo == g), 'stable');
        grupBirimEtiket(g) = strjoin(buGrupBirimler, '/');
    end

    % simdi de figur, eksenler ve tablonun yerlesimini kuruyoruz
    figW = 1240; figH = 720;
    fig = figure('Name', 'CSV Karsilastirma', 'NumberTitle', 'off', ...
                 'Color', 'w', 'Position', [60 60 figW figH], 'Resize', 'off');
    if isprop(fig, 'Theme')
        fig.Theme = 'light';
    end

    tabloYuksek = 0.26;
    tabloY = 0.03;
    ustBosluk = 0.03;
    ustSinir = 1 - ustBosluk;
    altSinir = tabloY + tabloYuksek + 0.05;
    araBosluk = 0.035;
    toplamPanelYukseklik = ustSinir - altSinir;
    panelH = (toplamPanelYukseklik - araBosluk * (nGrup - 1)) / nGrup;

    tGlobalMin = min(cellfun(@(x) ifelseEmpty(x, Inf, 'min'), zamanHucre));
    tGlobalMax = max(cellfun(@(x) ifelseEmpty(x, -Inf, 'max'), zamanHucre));

    axArr    = gobjects(nGrup, 1);
    crossArr = gobjects(nGrup, 1);
    renkler  = renkPaleti(n);
    lineArr  = gobjects(n, 1);
    dotArr   = gobjects(n, 1);

    grafikGenislik = 0.70;  % sagda goster/gizle paneline yer birakiyoruz

    for g = 1:nGrup
        yPos = ustSinir - g * panelH - (g - 1) * araBosluk;
        ax = axes(fig, 'Position', [0.07 yPos grafikGenislik panelH]); %#ok<LAXES>
        hold(ax, 'on'); grid(ax, 'on'); box(ax, 'on');
        ax.Color = 'w'; ax.GridAlpha = 0.25;
        ax.XColor = [0.15 0.15 0.15]; ax.YColor = [0.15 0.15 0.15];
        ylabel(ax, sprintf('Genlik (%s)', grupBirimEtiket(g)));
        if g == nGrup
            xlabel(ax, sprintf('Zaman (%cs)', char(956)));
        else
            ax.XTickLabel = {};
        end
        if isfinite(tGlobalMin) && isfinite(tGlobalMax) && tGlobalMax > tGlobalMin
            xlim(ax, [tGlobalMin, tGlobalMax]);
        end
        axArr(g) = ax;
        crossArr(g) = xline(ax, tGlobalMin, '--', 'Color', [0.6 0.6 0.6], 'Visible', 'off');
    end

    for i = 1:n
        if isempty(zamanHucre{i})
            continue;
        end
        g = grupNo(i);
        ax = axArr(g);
        lineArr(i) = plot(ax, zamanHucre{i}, degerHucre{i}, 'Color', renkler(i,:), ...
                           'LineWidth', 1.15, 'DisplayName', char(isim(i)));
        dotArr(i) = plot(ax, zamanHucre{i}(1), degerHucre{i}(1), 'o', 'MarkerSize', 5, ...
                          'MarkerFaceColor', renkler(i,:), 'MarkerEdgeColor', 'w', ...
                          'LineWidth', 1, 'Visible', 'off');
    end

    % goster/gizle paneli - karsilastirirken bazen sadece bir iki seriye
    % bakmak isteyip digerlerini gozden kaybetmek istiyorsun, o yuzden her
    % seriye kendi rengiyle isaretli bir onay kutusu koydum. Kutuyu
    % kaldirinca o seri grafikten anlik olarak kayboluyor, tekrar
    % isaretleyince geri geliyor. Renkli etiketler zaten kim-hangi-renk
    % bilgisini verdigi icin ayrica bir legend'a gerek kalmadi.
    seriGorunur = true(n, 1);

    panelXn = 0.80; panelWn = 0.17;
    panelYnBottom = altSinir;
    panelYnYukseklik = ustSinir - altSinir;
    panelXpx = panelXn * figW;
    panelYpx = panelYnBottom * figH;
    panelWpx = panelWn * figW;
    panelHpx = panelYnYukseklik * figH;

    seriPanel = uipanel(fig, 'Title', sprintf('Seriler (%d) - goster/gizle', n), ...
                         'FontSize', 8.5, 'Units', 'pixels', ...
                         'Position', [panelXpx panelYpx panelWpx panelHpx], ...
                         'BackgroundColor', 'w');
    try
        seriPanel.Scrollable = 'on';
    catch
        % daha eski bir MATLAB surumunde Scrollable ozelligi yoksa bu
        % satir hata verir, biz de sessizce gecip gideriz; cok sayida
        % seride en alttaki kutular panelin disinda kalabilir ama grafik
        % ve tablo yine de sorunsuz calisir
    end

    btnH = 22; rowH = 20; rowGap = 2; ustBosPx = 8;
    uicontrol(seriPanel, 'Style', 'pushbutton', 'String', 'Tumunu Goster', ...
              'Units', 'pixels', 'Position', [6 6 (panelWpx - 18) / 2 btnH], ...
              'FontSize', 7.5, 'Callback', @(~, ~) tumunuAyarla(true));
    uicontrol(seriPanel, 'Style', 'pushbutton', 'String', 'Tumunu Gizle', ...
              'Units', 'pixels', 'Position', [6 + (panelWpx - 18) / 2 + 6, 6, (panelWpx - 18) / 2, btnH], ...
              'FontSize', 7.5, 'Callback', @(~, ~) tumunuAyarla(false));

    chkArr = gobjects(n, 1);
    chkGenislik = panelWpx - 20;
    for i = 1:n
        yPix = btnH + ustBosPx + (i - 1) * (rowH + rowGap);
        chkArr(i) = uicontrol(seriPanel, 'Style', 'checkbox', 'Value', 1, ...
                               'String', char(isim(i)), 'Units', 'pixels', ...
                               'Position', [6 yPix chkGenislik rowH], ...
                               'ForegroundColor', renkler(i, :), 'FontWeight', 'bold', ...
                               'FontSize', 8, 'BackgroundColor', 'w', ...
                               'Callback', @(src, ~) seriGoster(i, src.Value));
    end

    % en altta da canli okuma tablosu duruyor
    baslangicVeri = table(isim, birim, nan(n,1), nan(n,1), ...
                          'VariableNames', {'Dosya','Birim','Zaman_us','Deger'});
    uit = uitable(fig, 'Data', baslangicVeri, ...
                  'ColumnName', {'Dosya', 'Birim', sprintf('Zaman (%cs)', char(956)), 'Deger'}, ...
                  'Units', 'normalized', 'Position', [0.03 tabloY 0.94 tabloYuksek], ...
                  'ColumnEditable', false(1,4), 'RowStriping', 'on', 'FontSize', 9);

    % fare grafik uzerinde gezdikce burasi tetiklenip her seyi guncelliyor
    fig.WindowButtonMotionFcn = @(~,~) guncelleOkuma();

    function guncelleOkuma()
        ax1 = axArr(1);
        pt = ax1.CurrentPoint;
        xq = pt(1,1);
        if ~isfinite(xq) || xq < tGlobalMin || xq > tGlobalMax
            set(crossArr, 'Visible', 'off');
            set(dotArr(isgraphics(dotArr)), 'Visible', 'off');
            return;
        end
        set(crossArr, 'Visible', 'on');
        for g = 1:nGrup
            crossArr(g).Value = xq;
        end

        zamanlar = nan(n,1);
        degerler = nan(n,1);
        for i = 1:n
            tv = zamanHucre{i};
            if isempty(tv)
                continue;
            end
            idx = enYakinIndeks(tv, xq, t0Vec(i), dtVec(i), nVec(i), esitAralikli(i));
            zamanlar(i) = tv(idx);
            degerler(i) = degerHucre{i}(idx);
            if isgraphics(dotArr(i))
                if seriGorunur(i)
                    dotArr(i).XData = zamanlar(i);
                    dotArr(i).YData = degerler(i);
                    dotArr(i).Visible = 'on';
                else
                    dotArr(i).Visible = 'off';
                end
            end
        end

        uit.Data = table(isim, birim, zamanlar, degerler, ...
                          'VariableNames', {'Dosya','Birim','Zaman_us','Deger'});
    end

    function seriGoster(i, deger)
        % bir serinin kendi kutusu tiklandiginda calisir
        seriGorunur(i) = logical(deger);
        if isgraphics(lineArr(i))
            if seriGorunur(i)
                lineArr(i).Visible = 'on';
            else
                lineArr(i).Visible = 'off';
                if isgraphics(dotArr(i))
                    dotArr(i).Visible = 'off';
                end
            end
        end
    end

    function tumunuAyarla(goster)
        % "Tumunu Goster" / "Tumunu Gizle" butonlarina basildiginda calisir
        seriGorunur(:) = goster;
        for k = 1:n
            if isgraphics(lineArr(k))
                if goster
                    lineArr(k).Visible = 'on';
                else
                    lineArr(k).Visible = 'off';
                end
            end
            if isgraphics(dotArr(k)) && ~goster
                dotArr(k).Visible = 'off';
            end
            if isgraphics(chkArr(k))
                chkArr(k).Value = goster;
            end
        end
    end
end

function idx = enYakinIndeks(t, xq, t0, dt, n, esitMi)
%ENYAKINIDEKS Verilen bir zaman noktasina en yakin ornegin indeksini
%bulur. Ornekler esit araliklarla alinmissa direkt formulle O(1) hesaplar
%(bunu her fare hareketinde tekrar tekrar cagirdigimiz icin onemli),
%degilse klasik en-yakin-nokta aramasina duser.
    if esitMi && dt ~= 0
        idx = round((xq - t0) / dt) + 1;
        idx = min(max(idx, 1), n);
    else
        [~, idx] = min(abs(t - xq));
    end
end

function renkler = renkPaleti(n)
%RENKPALETI Seriler icin renk uretir. 8'e kadar elle secilmis, birbirinden
%kolayca ayirt edilen sabit renkler kullaniliyor; daha fazla seri olursa
%turbo renk haritasina geciliyor (bu durumda zaten renkten cok goster/gizle
%panelindeki isimlere bakmak daha guvenilir).
    temel = [ ...
        0.1647 0.4706 0.8392;   % mavi
        0.1059 0.6863 0.4784;   % yesil (aqua)
        0.9294 0.6314 0.0000;   % sari
        0.0000 0.5137 0.0000;   % koyu yesil
        0.2902 0.2275 0.6549;   % mor
        0.8902 0.2863 0.2824;   % kirmizi
        0.9098 0.4824 0.6392;   % magenta
        0.9216 0.4078 0.2039]; % turuncu

    if n <= size(temel, 1)
        renkler = temel(1:n, :);
    else
        renkler = turbo(n);
    end
end

function y = ifelseEmpty(x, defaultVal, fn)
%IFELSEEMPTY min/max fonksiyonlari bos vektorde hata verdigi icin yazdigim
%kucuk bir yardimci - bos gelirse hata yerine belirttigin varsayilan
%degeri dondurur.
    if isempty(x)
        y = defaultVal;
    elseif strcmp(fn, 'min')
        y = min(x);
    else
        y = max(x);
    end
end
