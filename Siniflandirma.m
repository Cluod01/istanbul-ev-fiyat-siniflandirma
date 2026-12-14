function [K] = Siniflandirma(egitim, test, siniflandirmaYontem)
    % egitim: Eğitim hücre dizisi (CxN)
    % test: Test hücre dizisi (CxM)
    % siniflandirmaYontem.isim: 'SVM'
    % siniflandirmaYontem.izdusum: 'linear'
    
    C = size(egitim, 1);
    max_N_test = size(test, 2);
    K = zeros(C, max_N_test);
    
    % Hücre dizilerinden matris formatına hızlı dönüştürme (cell2mat)
    X_train = [];
    Y_train = [];
    for c = 1:C
        N_c = sum(~cellfun(@isempty, egitim(c, :)));
        samples = cell2mat(egitim(c, 1:N_c))';
        X_train = [X_train; samples];
        Y_train = [Y_train; ones(N_c, 1) * c];
    end
    
    % Sınıflandırıcıyı Eğit ve Tahmin Et
    if strcmp(siniflandirmaYontem.isim, 'SVM')
        if strcmp(siniflandirmaYontem.izdusum, 'linear')
            model = fitcsvm(X_train, Y_train, 'KernelFunction', 'linear', 'Standardize', true);
        else
            model = fitcsvm(X_train, Y_train, 'KernelFunction', 'rbf', 'Standardize', true);
        end
        
        % Test verilerini toplu olarak matrise dönüştür ve hızlıca tahmin et
        X_test = [];
        test_counts = zeros(1, C);
        for c = 1:C
            test_counts(c) = sum(~cellfun(@isempty, test(c, :)));
            samples = cell2mat(test(c, 1:test_counts(c)))';
            X_test = [X_test; samples];
        end
        
        all_preds = predict(model, X_test);
        
        % Tahminleri K matrisine dağıt
        idx = 1;
        for c = 1:C
            K(c, 1:test_counts(c)) = all_preds(idx : idx + test_counts(c) - 1)';
            idx = idx + test_counts(c);
        end
        
    elseif strcmp(siniflandirmaYontem.isim, 'Bayes')
        % Bayes sınıflandırıcıyı çağır (eğer mevcutsa)
        if exist('BayesSiniflandirici', 'file')
            P_w = ones(1, C) / C;
            K = BayesSiniflandirici(egitim, test, P_w);
        else
            error('BayesSiniflandirici.m dosyası bulunamadı!');
        end
    else
        % Varsayılan olarak k-NN sınıflandırıcı
        model = fitcknn(X_train, Y_train, 'NumNeighbors', 3);
        X_test = [];
        test_counts = zeros(1, C);
        for c = 1:C
            test_counts(c) = sum(~cellfun(@isempty, test(c, :)));
            samples = cell2mat(test(c, 1:test_counts(c)))';
            X_test = [X_test; samples];
        end
        
        all_preds = predict(model, X_test);
        
        idx = 1;
        for c = 1:C
            K(c, 1:test_counts(c)) = all_preds(idx : idx + test_counts(c) - 1)';
            idx = idx + test_counts(c);
        end
    end
end
