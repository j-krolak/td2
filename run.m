clear; close all; clc;

snr = 1:60;                       % zakres SNR [dB]

b21 = zad21(snr);                 % 64-QAM,   1 znak  = 1 symbol
b22 = zad22(snr);                 % 4-QAM,    1 znak  = 3 symbole
b23 = zad23(snr);                 % 4096-QAM, 2 znaki = 1 symbol

% skala logarytmiczna nie pokazuje zera, wiec podnosimy zera do malej wartosci
floor_val = 1e-5;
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
