# Zadania 21–23: kodowanie, modulacja, szum, demodulacja (MATLAB)

Pliki do oddania: `zad21.m`, `zad22.m`, `zad23.m`, `run.m` (wszystkie w jednym folderze razem z `plik.txt`).

Kod nie był uruchamiany w MATLAB-ie. Przed oddaniem uruchom `run.m` na swoim `plik.txt` i sprawdź, czy wszystko działa.

---

## 1. Polecenie w skrócie

1. Wczytać z `plik.txt` 1000 słów.
2. Sprawdzić, z jakiego zakresu są kody ASCII znaków, i zapisać je optymalnie jako liczby z zakresu 0..63.
3. Dla każdego zadania: kodowanie → modulacja → kanał z szumem gaussowskim → demodulacja → dekodowanie.
4. Policzyć średnią stopę błędów dla całej macierzy 1000 słów, dla SNR np. 1..60 dB.
5. Narysować wszystko na jednym wykresie skryptem `run.m` i wyciągnąć wnioski.

| Zadanie | Modulacja | Kodowanie | Punkty |
|---|---|---|---|
| 21 | 64-QAM | 1 znak ASCII = 1 symbol | 1 |
| 22 | 4-QAM | 1 znak ASCII = 3 symbole | 2 |
| 23 | 4096-QAM | 2 znaki ASCII = 1 symbol | 2 |

---

## 2. Pomysł (najważniejsze do zrozumienia)

### Wczytanie

```matlab
tablica = textread('plik.txt', '%s');       % komórki ze słowami
kody = double(cell2mat(tablica));            % macierz 1000 x L kodów ASCII
```

- `textread` wczytuje słowa do tablicy komórkowej (każde słowo to jedna komórka).
- `cell2mat` skleja je w macierz znaków (to działa, gdy wszystkie słowa mają tę samą długość L).
- `double` zamienia znaki na liczby, czyli kody ASCII (np. `'A'` → 65).

### Zakres ASCII i zapis w <0;63>

Znaków w pliku jest mało (np. same litery), więc ich kody leżą w wąskim przedziale. Odejmujemy najmniejszy kod (`offset = min(kody(:))`), więc znaki dostają numery od 0 w górę.

```matlab
offset = min(kody(:));
s = kody - offset;           % teraz wartości 0..(max-min)
```

- 64 wartości (0..63) zmieszczą się w 6 bitach (2⁶ = 64).
- Przykład: litery `A`–`z` to kody 65..122, czyli rozstęp 57 → po odjęciu 65 dostajemy 0..57, mieści się w 0..63.
- `assert(max(s) <= 63, ...)` w kodzie zatrzyma program z komunikatem, jeśli znaki jednak się nie zmieszczą. Wtedy wypisz `min(kody(:))` i `max(kody(:))` i sprawdź, co jest w pliku.

### Trzy sposoby zapisu znaku

Każdy znak to liczba 0..63 (6 bitów). 6 bitów można rozciąć na symbole różnie:

| Zadanie | Modulacja | Bity na symbol | Symboli na znak |
|---|---|---|---|
| 21 | 64-QAM (2⁶) | 6 | 1 |
| 22 | 4-QAM (2²) | 2 | 3 |
| 23 | 4096-QAM (2¹²) | 12 | 0,5 (2 znaki na symbol) |

**Zad. 22:** liczba 0..63 to trzy "cyfry" w systemie o podstawie 4 (4³ = 64):

```matlab
d1 = floor(s/16);          % najstarsza cyfra
d2 = mod(floor(s/4), 4);
d3 = mod(s, 4);            % najmłodsza cyfra
```

Przykład: s = 37 → d1 = 2, d2 = 1, d3 = 1 (bo 2·16 + 1·4 + 1 = 37). Odtwarzanie: `s = d1*16 + d2*4 + d3`.

**Zad. 23:** dwa znaki `s1`, `s2` (obydwa 0..63) łączymy w jedną liczbę 0..4095:

```matlab
sym = s1*64 + s2;          % składanie
s1  = floor(sym/64);       % rozkładanie
s2  = mod(sym, 64);
```

Przykład: s1 = 5, s2 = 20 → sym = 5·64 + 20 = 340.

### Kanał, demodulacja, błędy

```matlab
rx   = awgn(tx, snr, 'measured');                      % dodaj szum gaussowski
s_rx = qamdemod(rx, M, 'UnitAveragePower', true);      % odbiornik
ber  = mean(s_rx ~= s);                                % ułamek błędnych znaków
```

- `s_rx ~= s` daje wektor zer i jedynek (1 tam, gdzie znak się różni).
- `mean` tego wektora to ułamek błędnych znaków, czyli stopa błędów.
- Znak jest błędny, jeśli którakolwiek jego część (np. którakolwiek z 3 cyfr w zad. 22) została źle odczytana.

---

## 3. Kod

### zad21.m: 64-QAM, 1 znak = 1 symbol

```matlab
function ber = zad21(snr_list)
% Zadanie 21 - QAM 64: jeden znak ASCII = jeden symbol modulacji
if nargin < 1, snr_list = 1:60; end

tablica = textread('plik.txt', '%s');
kody = double(cell2mat(tablica));      % macierz 1000 x L

offset = min(kody(:));
s = kody.' - offset;                   % znaki słowo po słowie
s = s(:);                              % wektor kolumnowy 0..63
assert(max(s) <= 63, 'Znaki nie mieszcza sie w 64 wartosciach');

M = 64;
tx = qammod(s, M, 'UnitAveragePower', true);

ber = zeros(size(snr_list));
for k = 1:numel(snr_list)
    rx   = awgn(tx, snr_list(k), 'measured');
    s_rx = qamdemod(rx, M, 'UnitAveragePower', true);
    ber(k) = mean(s_rx ~= s);
end
end
```

### zad22.m: 4-QAM, 1 znak = 3 symbole

```matlab
function ber = zad22(snr_list)
% Zadanie 22 - QAM 4: jeden znak ASCII = trzy symbole modulacji
if nargin < 1, snr_list = 1:60; end

tablica = textread('plik.txt', '%s');
kody = double(cell2mat(tablica));

offset = min(kody(:));
s = kody.' - offset;
s = s(:);
assert(max(s) <= 63, 'Znaki nie mieszcza sie w 64 wartosciach');

d = [floor(s/16), mod(floor(s/4), 4), mod(s, 4)];   % N x 3 cyfry czwórkowe
sym = reshape(d.', [], 1);                          % 3 symbole po kolei dla każdego znaku

M = 4;
tx = qammod(sym, M, 'UnitAveragePower', true);

ber = zeros(size(snr_list));
for k = 1:numel(snr_list)
    rx     = awgn(tx, snr_list(k), 'measured');
    sym_rx = qamdemod(rx, M, 'UnitAveragePower', true);

    d_rx = reshape(sym_rx, 3, []).';                % z powrotem N x 3
    s_rx = d_rx(:,1)*16 + d_rx(:,2)*4 + d_rx(:,3);

    ber(k) = mean(s_rx ~= s);
end
end
```

### zad23.m: 4096-QAM, 2 znaki = 1 symbol

```matlab
function ber = zad23(snr_list)
% Zadanie 23 - QAM 4096: dwa znaki ASCII = jeden symbol modulacji
if nargin < 1, snr_list = 1:60; end

tablica = textread('plik.txt', '%s');
kody = double(cell2mat(tablica));

offset = min(kody(:));
s = kody.' - offset;
s = s(:);
assert(max(s) <= 63, 'Znaki nie mieszcza sie w 64 wartosciach');

n = numel(s);
if mod(n, 2) == 1
    s(end+1) = 0;                                   % parzysta liczba znaków
end

p   = reshape(s, 2, []).';                          % pary znaków
sym = p(:,1)*64 + p(:,2);                           % 0..4095

M = 4096;
tx = qammod(sym, M, 'UnitAveragePower', true);

ber = zeros(size(snr_list));
for k = 1:numel(snr_list)
    rx     = awgn(tx, snr_list(k), 'measured');
    sym_rx = qamdemod(rx, M, 'UnitAveragePower', true);

    s1 = floor(sym_rx/64);
    s2 = mod(sym_rx, 64);
    s_rx = reshape([s1 s2].', [], 1);

    ber(k) = mean(s_rx(1:n) ~= s(1:n));
end
end
```

### run.m: wykres zbiorczy

```matlab
clear; close all; clc;

snr = 1:60;                       % zakres SNR [dB]

b21 = zad21(snr);                 % 64-QAM,   1 znak  = 1 symbol
b22 = zad22(snr);                 % 4-QAM,    1 znak  = 3 symbole
b23 = zad23(snr);                 % 4096-QAM, 2 znaki = 1 symbol

floor_val = 1e-5;                 % skala log nie pokazuje zera
f = @(b) max(b, floor_val);

figure;
semilogy(snr, f(b21), 'b-o', 'LineWidth', 1.5, 'MarkerSize', 4); hold on;
semilogy(snr, f(b22), 'r-s', 'LineWidth', 1.5, 'MarkerSize', 4);
semilogy(snr, f(b23), 'g-^', 'LineWidth', 1.5, 'MarkerSize', 4);
grid on;
xlabel('SNR [dB]');
ylabel('Srednia stopa bledow znakow');
title('Stopa bledow dla 1000 slow w zaleznosci od SNR');
legend('64-QAM (1 znak/symbol)', '4-QAM (1 znak/3 symbole)', ...
       '4096-QAM (2 znaki/symbol)', 'Location', 'southwest');
ylim([floor_val 1]);
```

---

## 4. Skąd każda linijka (pytania, które mogą paść)

| Linijka | Po co |
|---|---|
| `kody.' - offset` | transpozycja, żeby znaki szły słowo po słowie (przy `s(:)` MATLAB czyta kolumnami); `offset` przesuwa kody do 0..63 |
| `qammod(s, M, 'UnitAveragePower', true)` | zamiana liczb 0..M−1 na punkty zespolone o średniej mocy 1 |
| `awgn(tx, snr, 'measured')` | szum gaussowski o zadanym SNR (moc sygnału mierzona automatycznie) |
| `qamdemod(...)` | odbiornik: najbliższy punkt konstelacji → numer symbolu |
| `reshape(d.', [], 1)` | rozwija macierz N×3 w ciąg: 3 cyfry znaku 1, potem 3 cyfry znaku 2 itd. |
| `reshape(sym_rx, 3, []).'` | odwrotność: ciąg symboli z powrotem w macierz N×3 |
| `mean(s_rx ~= s)` | ułamek znaków, które się różnią (stopa błędów) |
| `semilogy` + `max(b, 1e-5)` | skala logarytmiczna na osi Y; zera (brak błędów) podnosimy, bo log(0) nie istnieje |

---

## 5. Czego spodziewać się na wykresie i wnioski

Wartości liczbowe poniżej są orientacyjne, dokładny kształt zobaczysz sam po uruchomieniu.

- **4-QAM** (czerwona): spada najwcześniej, bo ma tylko 4 punkty, odległe od siebie, więc jest najodporniejsza na szum. Błąd znaku pojawia się, gdy pomyli się którykolwiek z 3 symboli, więc przy bardzo małym SNR jest gorzej niż błąd pojedynczego symbolu.
- **64-QAM** (niebieska): opada później, mniej więcej przy 20–30 dB. Jeden symbol niesie cały znak.
- **4096-QAM** (zielona): opada najpóźniej, rzędu 40–50 dB, bo punkty leżą bardzo gęsto. Jeden błędny symbol psuje od razu 2 znaki.
- Każda krzywa to kształt "schodzącego zbocza": wysoki błąd przy małym SNR, a po przekroczeniu progu gwałtowny spadek do zera.

**Wnioski do wpisania:**

1. Im wyższy rząd modulacji (więcej punktów konstelacji), tym wyższe SNR jest potrzebne do bezbłędnej transmisji.
2. Wyższa modulacja daje większą przepustowość (więcej bitów na symbol), ale mniejszą odporność na szum. Przy modulacji niskiego rzędu jest odwrotnie.
3. Przejście z 64-QAM do 4096-QAM wymaga około 18 dB więcej SNR (każde podwojenie liczby punktów na oś to około 6 dB).
4. Dla niskiego SNR opłaca się niski rząd modulacji (np. 4-QAM), a dla wysokiego SNR wysoki rząd (np. 4096-QAM), co wykorzystują systemy z adaptacyjną modulacją (np. Wi-Fi, LTE).
5. Stopa błędów znaków zależy też od sposobu kodowania: w zad. 22 znak składa się z 3 symboli, więc ma 3 szanse na błąd, a w zad. 23 jeden symbol niesie 2 znaki, więc błąd symbolu psuje oba.

---

## 6. Możliwe problemy

| Problem | Rozwiązanie |
|---|---|
| `textread` nie działa lub jest ostrzeżenie o przestarzałej funkcji | użyj `tablica = textscan(fopen('plik.txt'), '%s'); tablica = tablica{1};` albo `strsplit(fileread('plik.txt'))` |
| `cell2mat` zgłasza błąd wymiarów | słowa mają różną długość; uzupełnij krótsze spacjami lub zerami do wspólnej długości przed sklejeniem |
| `assert` zatrzymuje program | wypisz `min(kody(:))` i `max(kody(:))`; rozstęp przekracza 63, więc sprawdź plik (może są znaki specjalne) |
| Skrypt działa zbyt długo | zmniejsz zakres SNR, np. `snr = 1:3:60` (krok co 3 dB) |
| Wykres bez widocznych różnic | zwiększ `ylim`, użyj `semilogy` (jest w kodzie) |
| `awgn` lub `qammod` nie istnieje | brak Communications Toolbox, użyj ręcznej wersji z notatek (sekcja o 16-QAM ręcznie) |
