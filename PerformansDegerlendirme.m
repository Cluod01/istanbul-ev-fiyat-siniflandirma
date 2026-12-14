function [bilesenler, sinif_metrikleri, makro_metrikler, micro_metrikler, agirlikli_metrikler] = PerformansDegerlendirme(KarMat)
    % KarMat: C x C confusion matrix
    C = size(KarMat, 1);
    
    bilesenler = struct('TP', {}, 'TN', {}, 'FP', {}, 'FN', {});
    sinif_metrikleri = struct('Accuracy', {}, 'Sensitivity', {}, 'Specificity', {}, 'Precision', {}, 'F1', {});
    
    total_samples = sum(KarMat(:));
    class_support = sum(KarMat, 2); % Her sınıftaki gerçek eleman sayısı
    
    % Her sınıf için TP, TN, FP, FN ve metrikleri hesapla
    for c = 1:C
        TP = KarMat(c, c);
        FN = sum(KarMat(c, :)) - TP;
        FP = sum(KarMat(:, c)) - TP;
        TN = total_samples - TP - FN - FP;
        
        bilesenler(c).TP = TP;
        bilesenler(c).TN = TN;
        bilesenler(c).FP = FP;
        bilesenler(c).FN = FN;
        
        % Metrikler
        if (TP + TN + FP + FN) > 0
            acc = (TP + TN) / (TP + TN + FP + FN);
        else
            acc = 0;
        end
        
        if (TP + FN) > 0
            sens = TP / (TP + FN); % Duyarlılık (Recall / Sensitivity)
        else
            sens = 0;
        end
        
        if (TN + FP) > 0
            spec = TN / (TN + FP); % Özgüllük (Specificity)
        else
            spec = 0;
        end
        
        if (TP + FP) > 0
            prec = TP / (TP + FP); % Kesinlik (Precision)
        else
            prec = 0;
        end
        
        if (prec + sens) > 0
            f1 = 2 * (prec * sens) / (prec + sens);
        else
            f1 = 0;
        end
        
        sinif_metrikleri(c).Accuracy = acc;
        sinif_metrikleri(c).Sensitivity = sens;
        sinif_metrikleri(c).Specificity = spec;
        sinif_metrikleri(c).Precision = prec;
        sinif_metrikleri(c).F1 = f1;
    end
    
    % Macro-Averaged Metrics (Sınıf metriklerinin direkt ortalaması)
    makro_metrikler.Accuracy = mean([sinif_metrikleri.Accuracy]);
    makro_metrikler.Sensitivity = mean([sinif_metrikleri.Sensitivity]);
    makro_metrikler.Specificity = mean([sinif_metrikleri.Specificity]);
    makro_metrikler.Precision = mean([sinif_metrikleri.Precision]);
    makro_metrikler.F1 = mean([sinif_metrikleri.F1]);
    
    % Micro-Averaged Metrics (Tüm TP, TN, FP, FN toplamları üzerinden tek hesaplama)
    micro_TP = sum([bilesenler.TP]);
    micro_TN = sum([bilesenler.TN]);
    micro_FP = sum([bilesenler.FP]);
    micro_FN = sum([bilesenler.FN]);
    
    if (micro_TP + micro_TN + micro_FP + micro_FN) > 0
        micro_metrikler.Accuracy = (micro_TP + micro_TN) / (micro_TP + micro_TN + micro_FP + micro_FN);
    else
        micro_metrikler.Accuracy = 0;
    end
    
    if (micro_TP + micro_FN) > 0
        micro_metrikler.Sensitivity = micro_TP / (micro_TP + micro_FN);
    else
        micro_metrikler.Sensitivity = 0;
    end
    
    if (micro_TN + micro_FP) > 0
        micro_metrikler.Specificity = micro_TN / (micro_TN + micro_FP);
    else
        micro_metrikler.Specificity = 0;
    end
    
    if (micro_TP + micro_FP) > 0
        micro_metrikler.Precision = micro_TP / (micro_TP + micro_FP);
    else
        micro_metrikler.Precision = 0;
    end
    
    if (micro_metrikler.Precision + micro_metrikler.Sensitivity) > 0
        micro_metrikler.F1 = 2 * (micro_metrikler.Precision * micro_metrikler.Sensitivity) / (micro_metrikler.Precision + micro_metrikler.Sensitivity);
    else
        micro_metrikler.F1 = 0;
    end
    
    % Weighted-Averaged Metrics (Her sınıfın eleman sayısına göre ağırlıklandırılmış metrikler)
    weights = class_support / total_samples;
    
    agirlikli_metrikler.Accuracy = sum([sinif_metrikleri.Accuracy] .* weights');
    agirlikli_metrikler.Sensitivity = sum([sinif_metrikleri.Sensitivity] .* weights');
    agirlikli_metrikler.Specificity = sum([sinif_metrikleri.Specificity] .* weights');
    agirlikli_metrikler.Precision = sum([sinif_metrikleri.Precision] .* weights');
    agirlikli_metrikler.F1 = sum([sinif_metrikleri.F1] .* weights');
end
