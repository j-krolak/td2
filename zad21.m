function ber = zad21(snr_list)
% Zadanie 21 - QAM 64: jeden znak ASCII = jeden symbol modulacji
% Wejscie : snr_list - wektor wartosci SNR [dB] (domyslnie 1:60)
% Wyjscie : ber      - srednia stopa bledow znakow dla kazdego SNR

if nargin < 1, snr_list = 1:60; end

% --- 1. wczytanie 1000 slow i zamiana na kody ASCII ---
tablica = textread('plik.txt', '%s');
kody = double(cell2mat(tablica));      % macierz 1000 x L (kody ASCII)

% --- 2. zakres znakow i przesuniecie do <0;63> ---
offset = min(kody(:));
s = kody.' - offset;                   % transpozycja: znaki idą słowo po słowie
s = s(:);                              % wektor kolumnowy 0..63
assert(max(s) <= 63, 'Znaki nie mieszcza sie w 64 wartosciach');

% --- 3. modulacja 64-QAM: 1 znak = 1 symbol ---
M = 64;
tx = qammod(s, M, 'UnitAveragePower', true);

% --- 4. kanal + demodulacja + liczenie bledow ---
ber = zeros(size(snr_list));
for k = 1:numel(snr_list)
    rx   = awgn(tx, snr_list(k), 'measured');                 % szum gaussowski
    s_rx = qamdemod(rx, M, 'UnitAveragePower', true);         % demodulacja
    ber(k) = mean(s_rx ~= s);                                 % ulamek blednych znakow
end
end
