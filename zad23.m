function ber = zad23(snr_list)
% Zadanie 23 - QAM 4096: dwa znaki ASCII = jeden symbol modulacji
% (4096 = 64*64, wiec dwa znaki 0..63 skladamy w jedna liczbe 0..4095)

if nargin < 1, snr_list = 1:60; end

% --- 1. wczytanie i kody ASCII ---
tablica = textread('plik.txt', '%s');
kody = double(cell2mat(tablica));

% --- 2. przesuniecie do <0;63> ---
offset = min(kody(:));
s = kody.' - offset;
s = s(:);
assert(max(s) <= 63, 'Znaki nie mieszcza sie w 64 wartosciach');

% parzysta liczba znakow (na wypadek nieparzystej - dopisz zero)
n = numel(s);
if mod(n, 2) == 1
    s(end+1) = 0;
end

% --- 3. dwa znaki -> jeden symbol 0..4095 ---
p   = reshape(s, 2, []).';             % N/2 x 2 (pary znakow)
sym = p(:,1)*64 + p(:,2);

% --- 4. modulacja 4096-QAM ---
M = 4096;
tx = qammod(sym, M, 'UnitAveragePower', true);

% --- 5. kanal + demodulacja + dekodowanie + bledy ---
ber = zeros(size(snr_list));
for k = 1:numel(snr_list)
    rx     = awgn(tx, snr_list(k), 'measured');
    sym_rx = qamdemod(rx, M, 'UnitAveragePower', true);

    s1 = floor(sym_rx/64);                          % pierwszy znak pary
    s2 = mod(sym_rx, 64);                           % drugi znak pary
    s_rx = reshape([s1 s2].', [], 1);               % z powrotem jeden dlugi wektor

    ber(k) = mean(s_rx(1:n) ~= s(1:n));             % bez ewentualnego znaku dopisanego
end
end
