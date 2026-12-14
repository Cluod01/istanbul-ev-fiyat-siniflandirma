function [KarMat] = KarmasiklikMatrisi(sinif)
    % sinif: tahmin sonuç matrisi K (C x max_N_test)
    % K(c, i) -> Gerçek sınıfı c olan i. test örneğinin tahmin edilen sınıfı
    
    C = size(sinif, 1);
    KarMat = zeros(C, C);
    
    for c = 1:C
        % Gerçek sınıfı c olan ve tahmini yapılmış (sıfırdan büyük) elemanları bul
        predictions = sinif(c, sinif(c, :) > 0);
        for p = 1:length(predictions)
            pred_class = predictions(p);
            if pred_class >= 1 && pred_class <= C
                KarMat(c, pred_class) = KarMat(c, pred_class) + 1;
            end
        end
    end
end
