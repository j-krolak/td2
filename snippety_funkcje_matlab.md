# Snippety: jak działają funkcje z labu (MATLAB)

Każdy snippet wklej do MATLAB-a i uruchom. Pod nim jest wynik, który powinieneś dostać. Gdy wynik jest losowy, napisałem "np." albo "≈". Żeby losowość się powtarzała, wpisz na początku `rng(1)`.

Spis: [1. Podstawy](#1-podstawy-indeksowanie-wektory) · [2. Liczby i znaki](#2-kody-ascii-i-wczytywanie-z-pliku) · [3. Dzielenie, reszta, reshape](#3-reszta-z-dzielenia-i-reshape-do-kodowania-znaków) · [4. Moc i SNR](#4-moc-i-snr) · [5. Communications Toolbox](#5-funkcje-z-communications-toolbox) · [6. Błędy](#6-liczenie-błędów) · [7. Wykresy](#7-wykresy) · [8. Pętla for](#8-pętla-for-i-tekst)

---

## 1. Podstawy: indeksowanie, wektory

### Tworzenie: `[ ]`

```matlab
x = [10 20 30 40 50]     % wiersz (spacje)
y = [10; 20; 30]         % kolumna (średniki)
A = [1 2 3; 4 5 6]       % macierz 2x3
```

### Indeksowanie: `( )`, numeracja od 1

```matlab
x = [10 20 30 40 50];
x(1)          % 10
x(end)        % 50
x(2:4)        % 20 30 40
x(end-1:end)  % 40 50
x(x > 25)     % 30 40 50

A = [1 2 3; 4 5 6; 7 8 9];
A(2,3)        % 6       (wiersz 2, kolumna 3)
A(1,:)        % 1 2 3   (cały wiersz 1)
A(:,2)        % 2 5 8   (cała kolumna 2)
A(:)          % 1 4 7 2 5 8 3 6 9  (macierz rozwinięta kolumnami w jedną kolumnę)
```

### `min`, `max`, `mean`, `numel`, `size`

```matlab
x = [5 2 9];
min(x)              % 2
[m, i] = min(x)     % m = 2, i = 2  (wartość i numer pozycji)
max(x)              % 9
mean(x)             % 5.3333

A = [4 1; 3 8];
min(A)              % 3 1   (minimum każdej kolumny osobno)
min(A(:))           % 1     (minimum z całej macierzy)

numel([4 5 6])      % 3
size(zeros(2,3))    % 2 3
```

`min(kody(:))` w zadaniach 21 do 23 to dokładnie ta ostatnia wersja: jedna wartość z całej macierzy.

### `zeros`, `ones`, `unique`, `linspace`, zakres `:`

```matlab
zeros(1,3)             % 0 0 0
ones(2,2)              % 1 1; 1 1
unique([3 1 3 2 1])    % 1 2 3
linspace(0,1,5)        % 0 0.25 0.5 0.75 1
1:3:10                 % 1 4 7 10
10:-2:2                % 10 8 6 4 2
```

### Transpozycja

```matlab
x = [1; 2; 3];     % kolumna
x.'                % wiersz: 1 2 3

z = [1+2j; 3+4j];
z.'                % 1+2i  3+4i   (dobrze)
z'                 % 1-2i  3-4i   (sprzężone, zwykle niechciane)
```

### Działania po elementach (kropka!)

```matlab
a = [1 2 3];
a.^2          % 1 4 9
a.*[4 5 6]    % 4 10 18
a./2          % 0.5 1 1.5
```

---

## 2. Kody ASCII i wczytywanie z pliku

### `double` i `char`

```matlab
double('A')        % 65
double('abc')      % 97 98 99
char(65)           % 'A'
char([72 105])     % 'Hi'
```

### `cell2mat` na słowach tej samej długości

```matlab
c = {'abc'; 'def'};
cell2mat(c)                % ['abc'; 'def']  (macierz znaków 2x3)
double(cell2mat(c))        % 97  98  99
                           % 100 101 102
```

Jeśli słowa mają różną długość (np. `{'abc'; 'de'}`), `cell2mat` zgłosi błąd wymiarów. W zadaniu zakładamy, że wszystkie słowa mają tę samą długość.

### `textread` z pliku

```matlab
fid = fopen('test.txt', 'w');
fprintf(fid, 'abc\ndef\nghi\n');
fclose(fid);

t = textread('test.txt', '%s')      % komórka 3x1: {'abc'; 'def'; 'ghi'}
kody = double(cell2mat(t))          % macierz 3x3 kodów ASCII
```

`'%s'` znaczy "czytaj słowa (stringi)". Słowa oddzielone spacją lub nową linią trafiają do osobnych komórek.

### Przesunięcie do zakresu 0..63

```matlab
kody = double(cell2mat({'ABC'; 'Abz'}));   % 65 66 67; 65 98 122
min(kody(:))                                % 65
max(kody(:))                                % 122
s = kody - min(kody(:));                    % 0 1 2; 0 33 57
max(s(:))                                   % 57 (mieści się w 0..63)
```

---

## 3. Reszta z dzielenia i `reshape` do kodowania znaków

### `mod` i `floor`

```matlab
mod(7, 4)         % 3   (reszta z dzielenia)
floor(7/4)        % 1   (część całkowita)
mod(-1, 4)        % 3
mod(0:7, 4)       % 0 1 2 3 0 1 2 3
```

### Znak 0..63 jako trzy cyfry o podstawie 4 (zadanie 22)

```matlab
s = 37;
d1 = floor(s/16)          % 2
d2 = mod(floor(s/4), 4)   % 1
d3 = mod(s, 4)            % 1
d1*16 + d2*4 + d3         % 37  (odtworzenie)
```

Dla wektora znaków:

```matlab
s = [37; 5];
d = [floor(s/16), mod(floor(s/4),4), mod(s,4)]
% 2 1 1
% 0 1 1
```

### Dwa znaki 0..63 jako jedna liczba 0..4095 (zadanie 23)

```matlab
s1 = 5; s2 = 20;
sym = s1*64 + s2          % 340
floor(sym/64)             % 5   (pierwszy znak)
mod(sym, 64)              % 20  (drugi znak)
```

### `reshape`

```matlab
v = 1:6;
reshape(v, 2, 3)      % 1 3 5
                      % 2 4 6      (wypełnia kolumnami)
reshape(v, 3, [])     % 1 4
                      % 2 5
                      % 3 6       ([] = MATLAB sam wylicza ile kolumn)
reshape(v, [], 1)     % 1 2 3 4 5 6 (kolumna)
```

### Dlaczego `reshape(d.', [], 1)` w zadaniu 22

```matlab
d = [2 1 1; 0 1 1];        % wiersz = jeden znak (3 cyfry)
d.'                        % 2 0
                           % 1 1
                           % 1 1
reshape(d.', [], 1)        % 2 1 1 0 1 1   (cyfry znaku 1, potem znaku 2)
```

Odwrotnie (po demodulacji):

```matlab
sym_rx = [2 1 1 0 1 1].';
d_rx = reshape(sym_rx, 3, []).'    % 2 1 1
                                   % 0 1 1
```

### Pary znaków w zadaniu 23

```matlab
s = [5 20 7 3].';
p = reshape(s, 2, []).'         % 5 20
                                % 7  3
sym = p(:,1)*64 + p(:,2)        % 340; 451
```

---

## 4. Moc i SNR

### Moc to średnia z kwadratów

```matlab
x = [1 3 1 3];
mean(abs(x).^2)          % 5
```

### Dla liczb zespolonych: `abs`, `real`, `imag`, `angle`

```matlab
z = 3 + 4j;
real(z)         % 3
imag(z)         % 4
abs(z)          % 5       (długość, Pitagoras)
abs(z)^2        % 25      (moc = 3^2 + 4^2)
z^2             % -7+24i  (to NIE jest moc)
angle(1j)       % 1.5708  (kąt w radianach, czyli 90 stopni)
```

### Decybele

```matlab
10*log10(100)       % 20
10*log10(1000)      % 30
10*log10(1)         % 0
10^(20/10)          % 100
10^(10/10)          % 10
```

### Moc szumu z SNR

```matlab
Ps  = 1;
snr = 20;                    % dB
Pn  = Ps / 10^(snr/10)       % 0.01
```

### `randn` ma moc 1, przeskalowany ma moc Pn

```matlab
x = randn(1e5, 1);
mean(x.^2)                   % ≈ 1

Pn = 0.01;
szum = sqrt(Pn)*randn(1e5, 1);
mean(szum.^2)                % ≈ 0.01
```

### Szum zespolony (`Pn/2` na każdą składową)

```matlab
N = 1e5; Pn = 0.01;
szum = sqrt(Pn/2)*(randn(N,1) + 1j*randn(N,1));
mean(abs(szum).^2)           % ≈ 0.01
```

### Ręczne dodanie szumu i pomiar SNR

```matlab
N  = 5000;
tx = (randn(N,1) + 1j*randn(N,1));
tx = tx / sqrt(mean(abs(tx).^2));      % moc = 1
snr = 20;
Pn = 1 / 10^(snr/10);
rx = tx + sqrt(Pn/2)*(randn(N,1) + 1j*randn(N,1));
10*log10(mean(abs(tx).^2) / mean(abs(rx-tx).^2))   % ≈ 20
```

---

## 5. Funkcje z Communications Toolbox

Sprawdzenie, czy masz pakiet: `ver` (szukaj "Communications Toolbox").

### Uwaga o mapowaniu symboli

`qammod` domyślnie używa kodowania **Gray** (sąsiednie punkty różnią się jednym bitem). Nie zakładaj więc, że symbol 5 leży w konkretnym punkcie. Na labie to nie ma znaczenia, bo `qamdemod` ma to samo ustawienie domyślne i odtwarza tę samą liczbę. (W poprzedniej rozmowie podałem konkretne punkty dla `qammod(0,16)` i `qammod(5,16)`; nie polegaj na nich.)

### `qammod`: symbole na punkty

```matlab
p = qammod(0:15, 16);
numel(p)                          % 16
unique(real(p)).'                 % -3 -1 1 3
unique(imag(p)).'                 % -3 -1 1 3
mean(abs(p).^2)                   % 10  (moc bez normalizacji)

pn = qammod(0:15, 16, 'UnitAveragePower', true);
mean(abs(pn).^2)                  % 1   (moc po normalizacji)
```

### `qamdemod`: punkty z powrotem na symbole

```matlab
x = [0 5 10 15];
y = qammod(x, 16);
qamdemod(y, 16)                   % 0 5 10 15  (odtwarza dokładnie x)
```

Opcje muszą być takie same w obu funkcjach:

```matlab
y = qammod(x, 16, 'UnitAveragePower', true);
qamdemod(y, 16, 'UnitAveragePower', true)    % 0 5 10 15
```

### `awgn`: dodaje szum o zadanym SNR

```matlab
N  = 5000;
tx = qammod(randi([0 15], N, 1), 16, 'UnitAveragePower', true);
rx = awgn(tx, 20, 'measured');
10*log10(mean(abs(tx).^2) / mean(abs(rx-tx).^2))   % ≈ 20
```

### `scatterplot`: diagram konstelacji

```matlab
scatterplot(rx);            % nowe okno: punkty rx na płaszczyźnie I/Q
title('16-QAM, SNR = 20 dB');
```

To samo zwykłym `plot` (potrzebne do `subplot`):

```matlab
plot(real(rx), imag(rx), '.'); grid on; axis equal;
```

### Cały tor w kilku linijkach

```matlab
M    = 16;
data = randi([0 M-1], 1000, 1);
tx   = qammod(data, M, 'UnitAveragePower', true);
rx   = awgn(tx, 30, 'measured');
odb  = qamdemod(rx, M, 'UnitAveragePower', true);
[ile, ulamek] = symerr(data, odb)       % przy 30 dB zwykle ile = 0
```

---

## 6. Liczenie błędów

### `~=` i `mean`

```matlab
a = [1 2 3];
b = [1 5 3];
a ~= b            % 0 1 0   (1 tam, gdzie się różnią)
mean(a ~= b)      % 0.3333  (ułamek błędów)
```

### `symerr` i `biterr`

```matlab
wyslane  = [5 10 3];       % binarnie: 0101 1010 0011
odebrane = [5 11 3];       % binarnie: 0101 1011 0011

[n, r] = symerr(wyslane, odebrane)    % n = 1, r = 0.3333  (1 symbol z 3)
[n, r] = biterr(wyslane, odebrane)    % n = 1, r = 0.0833  (1 bit z 12)
```

### Zamiana liczby na bity

```matlab
de2bi(10, 4, 'left-msb')     % 1 0 1 0
bi2de([1 0 1 0], 'left-msb') % 10
```

---

## 7. Wykresy

### `plot` i styl linii

```matlab
x = 0:0.1:2*pi;
figure;
plot(x, sin(x));                 % linia
plot(x, sin(x), 'r.');           % czerwone kropki
plot(x, sin(x), 'b-o');          % niebieska linia z kółkami
title('sinus'); xlabel('x'); ylabel('sin(x)'); grid on;
```

Styl to trzeci argument w apostrofach (kolor, znacznik, linia). Tytuł ustawia się osobno funkcją `title`.

### `hold on`

```matlab
figure;
plot(x, sin(x));        % pierwszy wykres
hold on;                % nie kasuj
plot(x, cos(x));        % dorysuj na tym samym
hold off;
legend('sin', 'cos');
```

Bez `hold on` zostałby tylko drugi wykres (cosinus).

### `subplot(wiersze, kolumny, numer)`

```matlab
figure;
subplot(2,3,1); plot(1:10);           title('pole 1');
subplot(2,3,2); plot((1:10).^2);      title('pole 2');
subplot(2,3,3); plot(sin(1:0.1:10));  title('pole 3');
subplot(2,3,4); plot(1:10);           title('pole 4');
```

Pola numerowane są wierszami: w siatce 2×3 górny wiersz to 1, 2, 3, a dolny to 4, 5, 6.

### `subplot` + `hold on` razem (konstelacje)

```matlab
ref   = qammod(0:15, 16, 'UnitAveragePower', true);
lista = [30 20 10];
figure;
for k = 1:3
    rx = awgn(tx, lista(k), 'measured');
    subplot(1,3,k);
    plot(real(rx), imag(rx), '.'); hold on;
    plot(real(ref), imag(ref), 'r+', 'LineWidth', 1.5);
    grid on; axis equal;
    title(sprintf('SNR = %d dB', lista(k)));
end
```

Listę SNR trzymaj w zmiennej (`lista`) i bierz element przez `lista(k)`. MATLAB nie pozwala indeksować wprost literału, czyli zapis `[30 20 10](k)` nie zadziała.

### `semilogy` (skala logarytmiczna osi Y, jak w `run.m`)

```matlab
snr = 1:60;
b = 10.^(-snr/10);                 % przykładowa krzywa
figure; semilogy(snr, b, 'b-o'); grid on;
xlabel('SNR [dB]'); ylabel('stopa bledow');
```

Zera nie da się narysować w skali logarytmicznej, dlatego w `run.m` jest `max(b, 1e-5)`.

---

## 8. Pętla `for` i tekst

### `for`

```matlab
for i = 1:3
    disp(i)            % 1, 2, 3
end

lista = [30 25 20 10 0];
for k = 1:numel(lista)
    snr = lista(k);    % k-ty element listy
    disp(snr)
end

y = zeros(1,5);
for i = 1:5
    y(i) = i^2;
end
y                      % 1 4 9 16 25
```

### `sprintf` i `fprintf`

```matlab
sprintf('SNR = %d dB', 20)       % 'SNR = 20 dB'
sprintf('%.2f', pi)              % '3.14'
sprintf('%.4f', 0.123456)        % '0.1235'

fprintf('SNR = %2d dB: SER = %.4f\n', 20, 0.0123);
% SNR = 20 dB: SER = 0.0123
```

`%d` to liczba całkowita, `%.4f` to liczba z 4 miejscami po przecinku, `\n` to nowa linia.

### `if`

```matlab
n = 7;
if mod(n,2) == 1
    disp('nieparzysta')
else
    disp('parzysta')
end
```

---

## Szybka ściąga: gdzie szukać pomocy

- `help nazwa` pokazuje krótki opis w konsoli (np. `help min`).
- `doc nazwa` otwiera pełną dokumentację z przykładami (np. `doc qammod`).
- Online: mathworks.com/help, nazwa funkcji jest na końcu adresu (np. `.../ref/min.html`).
