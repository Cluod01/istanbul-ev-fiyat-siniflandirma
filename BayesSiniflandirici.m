function [K] = BayesSiniflandirici(Egitim, Test, P_w)
% BAYESSINIFLANDIRICI  Cok degiskenli Gauss dagilimi varsayimiyla Bayes karar kurali.
%
% Girdiler:
%   Egitim : C x N hucre dizisi, Egitim{c,i} = c. sinifin i. egitim vektoru (n x 1)
%   Test   : C x M hucre dizisi, Test{c,i}   = gercek sinifi c olan i. test vektoru
%   P_w    : 1 x C onsel (prior) olasiliklar
% Cikti:
%   K      : C x M matris, K(c,i) = Test{c,i} icin tahmin edilen sinif (bos hucreler icin 0)
%
% Not: Siniflarin ornek sayilari farkli olabilir; bos ([]) hucreler sayilmaz.

C = size(Egitim, 1);                                  % sinif sayisi
N_Egitim = zeros(1, C);
N_Test   = zeros(1, C);
for c = 1:C
    N_Egitim(c) = sum(~cellfun(@isempty, Egitim(c, :)));   % dolu egitim hucresi sayisi
    N_Test(c)   = sum(~cellfun(@isempty, Test(c, :)));     % dolu test hucresi sayisi
end
n_ = numel(Egitim{1,1});                              % oznitelik boyutu

%% Sinif ortalamalari ve kovaryans matrisleri
ort = cell(C, 1);
kov = cell(C, 1);
for c = 1:C
    X = cell2mat(Egitim(c, 1:N_Egitim(c)));           % n x N_c
    ort{c} = mean(X, 2);
    Xm = X - ort{c};
    kov{c} = (Xm * Xm') / N_Egitim(c) + eye(n_) * 1e-6;   % tekillige karsi kucuk duzenlilestirme
end

%% Olasilik hesabi ve karar
K = zeros(C, size(Test, 2));
for c = 1:C
    for i = 1:N_Test(c)
        x = Test{c, i};
        P = zeros(1, C);
        for j = 1:C
            payda = ((2*pi)^(n_/2)) * sqrt(det(kov{j}));
            pay   = -0.5 * (x - ort{j})' * (kov{j} \ (x - ort{j}));
            P(j)  = P_w(j) * exp(pay) / payda;        % sinifa ait olma olasiligi (olceksiz)
        end
        [~, K(c, i)] = max(P);                        % esitlikte ilk sinif secilir
    end
end
end
