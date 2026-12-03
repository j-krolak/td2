function ber = zad22(snr_list)
% Zadanie 22 - QAM 4: jeden znak ASCII = trzy symbole modulacji
% (64 wartosci = 4^3, wiec znak zapisujemy jako 3 cyfry w systemie czwórkowym)

if nargin < 1, snr_list = 1:60; end

% --- 1. wczytanie i kody ASCII ---
tablica = textread('plik.txt', '%s');
kody = double(cell2mat(tablica));

% --- 2. przesuniecie do <0;63> ---
offset = min(kody(:));
s = kody.' - offset;
s = s(:);                              % N x 1, wartosci 0..63
assert(max(s) <= 63, 'Znaki nie mieszcza sie w 64 wartosciach');

% --- 3. znak -> 3 cyfry czwórkowe (kazda 0..3) ---
d = [floor(s/16), mod(floor(s/4), 4), mod(s, 4)];   % N x 3
sym = reshape(d.', [], 1);                          % 3 symbole po kolei dla kazdego znaku

% --- 4. modulacja 4-QAM ---
M = 4;
tx = qammod(sym, M, 'UnitAveragePower', true);

% --- 5. kanal + demodulacja + dekodowanie + bledy ---
ber = zeros(size(snr_list));
for k = 1:numel(snr_list)
    rx     = awgn(tx, snr_list(k), 'measured');
    sym_rx = qamdemod(rx, M, 'UnitAveragePower', true);

    d_rx = reshape(sym_rx, 3, []).';                % z powrotem N x 3
    s_rx = d_rx(:,1)*16 + d_rx(:,2)*4 + d_rx(:,3);  % 3 cyfry -> znak 0..63

    ber(k) = mean(s_rx ~= s);                       % znak zly, jesli jakakolwiek cyfra zla
end
end
