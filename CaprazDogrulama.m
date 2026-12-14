function [DosyaYolu_Egitim, DosyaYolu_Test, KatlamaSayisi] = CaprazDogrulama(DosyaYolu, CapDogYontem)
% CAPRAZDOGRULAMA  Veriyi okur, fiyata gore etiketler, k-katlamali olarak
% boler ve her katlamayi Egitim/Test hucre dizileri halinde .mat olarak kaydeder.
%
% Girdiler:
%   DosyaYolu    : Proje klasoru (sonu dosya ayiriciyla biter)
%   CapDogYontem : .testYuzdesi (k = 100/testYuzdesi), .sinir (TL), .tohum (opsiyonel)
% Ciktilar:
%   DosyaYolu_Egitim, DosyaYolu_Test : Katlama .mat dosyalarinin klasorleri
%   KatlamaSayisi                    : k
%
% Kaydedilen hucre yapisi: Egitim{c,i} = c. sinifin i. ornegi (2x1 vektor:
% [Metrekare; Oda_Sayisi]). Siniflarin ornek sayilari farkli oldugundan
% kisa olan satirin sonundaki hucreler bos ([]) kalir.

    %% 1. Veriyi yukle
    csvFile = fullfile(DosyaYolu, 'data', 'istanbul-ev-fiyatlari.csv');
    if ~exist(csvFile, 'file')
        error('Veri dosyasi bulunamadi: %s', csvFile);
    end
    veriTablosu = readtable(csvFile);

    Ham_Veriler = [veriTablosu.Metrekare, veriTablosu.Oda_Sayisi]';
    Fiyatlar    = veriTablosu.Fiyat;

    % Eksik (NaN) satirlari at
    gecerli     = all(~isnan(Ham_Veriler), 1) & ~isnan(Fiyatlar)';
    Ham_Veriler = Ham_Veriler(:, gecerli);
    Fiyatlar    = Fiyatlar(gecerli);

    %% 2. Fiyata gore etiketle
    if isfield(CapDogYontem, 'sinir'), Sinir = CapDogYontem.sinir; else, Sinir = 4000000; end
    Sinif_Etiketleri = (Fiyatlar' > Sinir) + 1;   % 1: Ucuz, 2: Pahali

    S1_Verileri = Ham_Veriler(:, Sinif_Etiketleri == 1);
    S2_Verileri = Ham_Veriler(:, Sinif_Etiketleri == 2);
    fprintf('Sinif 1 (<= %d TL): %d ev | Sinif 2 (> %d TL): %d ev\n', ...
        Sinir, size(S1_Verileri, 2), Sinir, size(S2_Verileri, 2));

    %% 3. Katlama sayisi ve klasorler
    k = round(100 / CapDogYontem.testYuzdesi);
    KatlamaSayisi = k;

    DosyaYolu_Egitim = fullfile(DosyaYolu, 'Egitim_Katlamalari', filesep);
    DosyaYolu_Test   = fullfile(DosyaYolu, 'Test_Katlamalari', filesep);
    if ~exist(DosyaYolu_Egitim, 'dir'), mkdir(DosyaYolu_Egitim); end
    if ~exist(DosyaYolu_Test, 'dir'),   mkdir(DosyaYolu_Test);   end

    %% 4. Sinif bazinda (tabakali) k-katlamali bolme
    if isfield(CapDogYontem, 'tohum'), rng(CapDogYontem.tohum); end
    S1_Folds = cvpartition(size(S1_Verileri, 2), 'KFold', k);
    S2_Folds = cvpartition(size(S2_Verileri, 2), 'KFold', k);

    for f = 1:k
        Egitim1 = S1_Verileri(:, S1_Folds.training(f));
        Test1   = S1_Verileri(:, S1_Folds.test(f));
        Egitim2 = S2_Verileri(:, S2_Folds.training(f));
        Test2   = S2_Verileri(:, S2_Folds.test(f));

        % Hucre yapisina donustur
        Egitim = {};
        Test   = {};
        Egitim(1, 1:size(Egitim1, 2)) = num2cell(Egitim1, 1);
        Egitim(2, 1:size(Egitim2, 2)) = num2cell(Egitim2, 1);
        Test(1, 1:size(Test1, 2))     = num2cell(Test1, 1);
        Test(2, 1:size(Test2, 2))     = num2cell(Test2, 1);

        save(strcat(DosyaYolu_Egitim, int2str(f), '.mat'), 'Egitim');
        save(strcat(DosyaYolu_Test,   int2str(f), '.mat'), 'Test');
    end
end
