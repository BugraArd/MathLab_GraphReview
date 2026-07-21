function statsOut = plotScopeChannel(t, v, meta, figTitle, fileName, outDir, seriesColor)
%PLOTSCOPECHANNEL Tek bir kanalin verisini kendi figurunde ciziyor.
%   Fareyi figurun uzerinde gezdirdikce (WindowButtonMotionFcn sayesinde)
%   ustteki okuma kutusu ve kesisim cizgisi o anki zaman/deger ciftini
%   gosteriyor. Ustune MATLAB'in kendi veri imlecini de (tikla-sabitle)
%   actim. Figuru hem .fig olarak (MATLAB'de tekrar acilip incelenebilir)
%   hem de .png olarak (hizli goz atmak icin) kaydediyorum.

    tus = t * 1e6;  % mikrosaniye

    if isfield(meta, 'VerticalUnits')
        unit = meta.VerticalUnits;
    else
        unit = '';
    end

    vMin = min(v); vMax = max(v); vpp = vMax - vMin;
    vMean = mean(v); vRms = sqrt(mean(v.^2));

    statsOut = struct('Min', vMin, 'Maks', vMax, 'PikPik', vpp, ...
                       'Ortalama', vMean, 'RMS', vRms, 'Birim', unit);

    fig = figure('Name', fileName, 'NumberTitle', 'off', 'Color', 'w', ...
                 'Position', [80 80 900 460]);
    if isprop(fig, 'Theme')
        fig.Theme = 'light';
    end
    ax = axes(fig, 'Position', [0.09 0.14 0.86 0.62], 'Color', 'w', ...
              'XColor', [0.15 0.15 0.15], 'YColor', [0.15 0.15 0.15]);
    hold(ax, 'on');
    plot(ax, tus, v, 'Color', seriesColor, 'LineWidth', 1.4);
    grid(ax, 'on');
    ax.GridAlpha = 0.25;
    ax.Box = 'on';
    xlabel(ax, 'Zaman (\mus)');
    ylabel(ax, sprintf('Genlik (%s)', unit));
    title(ax, figTitle, 'Interpreter', 'none', 'FontSize', 10, 'Color', [0.1 0.1 0.1]);
    xlim(ax, [tus(1), tus(end)]);
    padY = max(vpp * 0.1, eps);
    ylim(ax, [vMin - padY, vMax + padY]);

    statsStr = sprintf(['Min: %.4g %s   Maks: %.4g %s   Pik-Pik: %.4g %s   ' ...
                         'Ortalama: %.4g %s   RMS: %.4g %s'], ...
                         vMin, unit, vMax, unit, vpp, unit, vMean, unit, vRms, unit);
    annotation(fig, 'textbox', [0.09 0.885 0.86 0.05], 'String', statsStr, ...
        'EdgeColor', 'none', 'FontSize', 8.5, 'Color', [0.30 0.30 0.30], ...
        'HorizontalAlignment', 'center');

    % ani deger okuma icin kesisim cizgisi ve nokta isaretcisi
    hCursor = xline(ax, tus(1), '--', 'Color', [0.55 0.55 0.55], 'Visible', 'off');
    hMarker = plot(ax, tus(1), v(1), 'o', 'MarkerSize', 6, ...
        'MarkerFaceColor', seriesColor, 'MarkerEdgeColor', 'w', 'LineWidth', 1, ...
        'Visible', 'off');
    hReadout = annotation(fig, 'textbox', [0.09 0.955 0.86 0.04], 'String', ...
        'Deger okumak icin fareyi grafik uzerinde gezdirin', ...
        'EdgeColor', 'none', 'FontSize', 9.5, 'FontWeight', 'bold', ...
        'Color', [0.05 0.05 0.05], 'HorizontalAlignment', 'center');

    fig.WindowButtonMotionFcn = @(src, evt) localUpdateReadout(ax, tus, v, hCursor, hMarker, hReadout, unit);

    dcm = datacursormode(fig);
    dcm.Enable = 'on';
    dcm.UpdateFcn = @(obj, event) localDatatip(event, unit);

    if ~exist(outDir, 'dir')
        mkdir(outDir);
    end
    try
        savefig(fig, fullfile(outDir, [fileName '.fig']));
    catch ME
        warning('plotScopeChannel:figKaydedilemedi', '%s icin .fig kaydedilemedi: %s', fileName, ME.message);
    end
    exportgraphics(fig, fullfile(outDir, [fileName '.png']), 'Resolution', 150);
end

function localUpdateReadout(ax, tus, v, hCursor, hMarker, hReadout, unit)
    pt = ax.CurrentPoint;
    xq = pt(1,1);
    if xq < tus(1) || xq > tus(end)
        hCursor.Visible = 'off';
        hMarker.Visible = 'off';
        return;
    end
    [~, idx] = min(abs(tus - xq));
    hCursor.Value = tus(idx);
    hCursor.Visible = 'on';
    hMarker.XData = tus(idx);
    hMarker.YData = v(idx);
    hMarker.Visible = 'on';
    hReadout.String = sprintf('Zaman: %.4f \\mus     Deger: %.4f %s', tus(idx), v(idx), unit);
end

function txt = localDatatip(event, unit)
    pos = event.Position;
    txt = {sprintf('Zaman: %.4f \\mus', pos(1)), sprintf('Deger: %.4f %s', pos(2), unit)};
end
