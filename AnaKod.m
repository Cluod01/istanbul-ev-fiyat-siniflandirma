%% ISTANBUL EV FIYATLARI - IKI SINIFLI SINIFLANDIRMA
% Metrekare ve Oda Sayisi ozniteliklerine gore evleri
% "Ucuz" (Sinif 1) / "Pahali" (Sinif 2) olarak siniflandirir.
%
% Calistirmak icin: Bu dosyayi MATLAB'de acip Run (F5).
close all; clear; clc;

%% PROJE KLASORU (otomatik bulunur, elle yol yazmaya gerek yok)
DosyaYolu = [fileparts(mfilename('fullpath')) filesep];

%% YONTEM SECIMI
% Capraz Dogrulama
CapDogYontem.isim        = 'kKatlamali';
CapDogYontem.testYuzdesi = 20;        % %20 test -> 5 katlamali capraz dogrulama
CapDogYontem.sinir       = 4000000;   % Sinif siniri (TL): <= sinir -> Sinif 1, > sinir -> Sinif 2
CapDogYontem.tohum       = 42;        % Tekrarlanabilir sonuclar icin rastgelelik tohumu

% Oznitelik Cikarimi
oznitelikYontem.isim  = 'DAA';        % PCA tabanli izdusum (bkz. README)
oznitelikYontem.boyut = 2;

% Siniflandirma  ('SVM', 'Bayes' veya 'kNN')
siniflandirmaYontem.isim    = 'SVM';
siniflandirmaYontem.izdusum = 'linear';   % SVM cekirdegi: 'linear' veya 'rbf'

%% CAPRAZ DOGRULAMA
[DosyaYolu_Egitim, DosyaYolu_Test, KatlamaSayisi] = CaprazDogrulama(DosyaYolu, CapDogYontem);

%% OZNITELIK CIKARIMI & SINIFLANDIRMA & PERFORMANS DEGERLENDIRME
for f = 1:KatlamaSayisi
    load(strcat(DosyaYolu_Egitim, int2str(f), '.mat'))   % -> Egitim
    load(strcat(DosyaYolu_Test,   int2str(f), '.mat'))   % -> Test

    oznitelikler = OznitelikCikarimi(Egitim, Test, oznitelikYontem);

    if strcmp(oznitelikYontem.isim, 'OVY') || strcmp(oznitelikYontem.isim, 'AOVY')
        sinif{f,1} = oznitelikler.sinif;
    else
        sinif{f,1} = Siniflandirma(oznitelikler.egitim, oznitelikler.test, siniflandirmaYontem);
    end

    KarMat{f,1} = KarmasiklikMatrisi(sinif{f,1});
    [bilesenler{f,1}, sinif_metrikleri{f,1}, makro_metrikler{f,1}, micro_metrikler{f,1}, agirlikli_metrikler{f,1}] = PerformansDegerlendirme(KarMat{f,1});
    fprintf('Katlama %d/%d tamamlandi.\n', f, KatlamaSayisi);
end

%% TUM KATLAMALARIN TOPLAM KARMASIKLIK MATRISI
TopKarMat = zeros(size(KarMat{1,1}));
for f = 1:KatlamaSayisi
    TopKarMat = TopKarMat + KarMat{f,1};
end

%% GENEL PERFORMANS
[GenelBilesenler, GenelSinif_metrikleri, GenelMakro_metrikler, GenelMicro_metrikler, GenelAgirlikli_metrikler] = PerformansDegerlendirme(TopKarMat);

%% SONUCLARI EKRANA YAZDIRMA
disp(' ');
disp('===========================================================');
disp('                GENEL PERFORMANS SONUCLARI                 ');
disp('===========================================================');
fprintf('Sinif siniri: %d TL | Siniflandirici: %s\n', CapDogYontem.sinir, siniflandirmaYontem.isim);
disp('Toplam Karmasiklik Matrisi (satir: gercek, sutun: tahmin):');
disp(TopKarMat);
disp('-----------------------------------------------------------');
for c = 1:size(TopKarMat, 1)
    fprintf('Sinif %d:\n', c);
    fprintf('  Dogruluk (Accuracy)    : %.2f%%\n', GenelSinif_metrikleri(c).Accuracy * 100);
    fprintf('  Duyarlilik (Recall)    : %.2f%%\n', GenelSinif_metrikleri(c).Sensitivity * 100);
    fprintf('  Ozgulluk (Specificity) : %.2f%%\n', GenelSinif_metrikleri(c).Specificity * 100);
    fprintf('  Kesinlik (Precision)   : %.2f%%\n', GenelSinif_metrikleri(c).Precision * 100);
    fprintf('  F1-Skoru               : %.2f%%\n', GenelSinif_metrikleri(c).F1 * 100);
end
disp('-----------------------------------------------------------');
fprintf('  Makro F1-Skoru     : %.2f%%\n', GenelMakro_metrikler.F1 * 100);
fprintf('  Mikro F1-Skoru     : %.2f%%\n', GenelMicro_metrikler.F1 * 100);
fprintf('  Agirlikli F1-Skoru : %.2f%%\n', GenelAgirlikli_metrikler.F1 * 100);
disp('===========================================================');
