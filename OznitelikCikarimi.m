function [oznitelikler] = OznitelikCikarimi(Egitim, Test, oznitelikYontem)
    % Egitim ve Test hücre dizileridir.
    % oznitelikYontem.isim: 'DAA'
    % oznitelikYontem.boyut: 2
    
    C = size(Egitim, 1);
    
    % Hücre dizilerinden matris formatına hızlı dönüştürme (cell2mat)
    X_train = [];
    train_counts = zeros(1, C);
    for c = 1:C
        train_counts(c) = sum(~cellfun(@isempty, Egitim(c, :)));
        samples = cell2mat(Egitim(c, 1:train_counts(c)))';
        X_train = [X_train; samples];
    end
    
    % DAA (PCA) tabanlı öznitelik çıkarımı
    if strcmp(oznitelikYontem.isim, 'DAA') || strcmp(oznitelikYontem.isim, 'PCA')
        coeff = pca(X_train);
        d = min(oznitelikYontem.boyut, size(X_train, 2));
        W = coeff(:, 1:d);
        
        % Eğitim verilerini izdüşür ve hızlıca hücre dizisine dönüştür (num2cell)
        oznitelikler.egitim = cell(size(Egitim));
        for c = 1:C
            projected = W' * cell2mat(Egitim(c, 1:train_counts(c)));
            oznitelikler.egitim(c, 1:train_counts(c)) = num2cell(projected, 1);
        end
        
        % Test verilerini izdüşür ve hızlıca hücre dizisine dönüştür
        oznitelikler.test = cell(size(Test));
        for c = 1:C
            N_test_c = sum(~cellfun(@isempty, Test(c, :)));
            projected_test = W' * cell2mat(Test(c, 1:N_test_c));
            oznitelikler.test(c, 1:N_test_c) = num2cell(projected_test, 1);
        end
    else
        % Varsayılan olarak doğrudan orijinal veriyi döndür
        oznitelikler.egitim = Egitim;
        oznitelikler.test = Test;
    end
    
    % OVY veya AOVY seçilirse, öznitelikler.sinif alanını doldur
    if strcmp(oznitelikYontem.isim, 'OVY') || strcmp(oznitelikYontem.isim, 'AOVY')
        oznitelikler.sinif = zeros(C, size(Test, 2));
    end
end
