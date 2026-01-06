%% ANÁLISIS DE CAPACIDAD Y DISTRIBUCIÓN (ESTILO VISUAL AVANZADO)
clc; clear; close all;

% 1. Carga Robusta de Datos
try
    opts = detectImportOptions('wine.xlsx');
    opts.VariableNamingRule = 'preserve';
    data = readtable('wine.xlsx', opts);
catch
    errordlg('No se encuentra wine.xlsx', 'Error'); return;
end

% 2. Configuración de la Figura (Formato Panorámico)
figure('Name', 'Análisis de Distribución - Calidad del Vino', ...
       'Color', 'w', 'Position', [100, 100, 1200, 500]);

%% --- VARIABLE 1: AZÚCAR RESIDUAL ---
subplot(1, 2, 1); % Lado Izquierdo
varData = data.("Azúcar Residual (g/L)");
nombreVar = "Azúcar Residual";
unidad = "g/L";
colorBarra = [0.0, 0.45, 0.74]; % Azul profesional

% Cálculos
mu = mean(varData);
sigma = std(varData);

hold on;
% A. Histograma de Densidad
h = histogram(varData, 15, 'Normalization', 'pdf', ...
    'FaceColor', colorBarra, 'FaceAlpha', 0.6, 'EdgeColor', 'w');

% B. Curva de Ajuste Normal (Extendida a los límites visuales)
limites = xlim(); % Captura el ancho total del gráfico
x_fit = linspace(limites(1), limites(2), 200);
y_fit = normpdf(x_fit, mu, sigma);
plot(x_fit, y_fit, 'Color', [0.2 0.2 0.2], 'LineStyle', '--', 'LineWidth', 2);

% C. Línea de la Media
xline(mu, 'Color', 'r', 'LineWidth', 1.5, 'LineStyle', '-');

% D. Caja de Estadísticas (Texto en el gráfico)
dim = [0.15 0.75 0.3 0.1]; % Posición x,y,ancho,alto (relativo al subplot)
str = {sprintf('Media (\\mu): %.2f %s', mu, unidad), ...
       sprintf('Desv. Est (\\sigma): %.2f', sigma), ...
       sprintf('N: %d', length(varData))};
annotation('textbox', dim, 'String', str, 'FitBoxToText', 'on', ...
           'BackgroundColor', 'w', 'FaceAlpha', 0.8, 'EdgeColor', 'k');

% Decoración
title(['Distribución de ' char(nombreVar)], 'FontSize', 12, 'FontWeight', 'bold');
xlabel([char(nombreVar) ' (' char(unidad) ')']);
ylabel('Densidad de Probabilidad');
grid on; grid minor;
legend({'Histograma', 'Curva Normal', 'Media'}, 'Location', 'northeast');
hold off;

%% --- VARIABLE 2: ALCOHOL ---
subplot(1, 2, 2); % Lado Derecho
varData = data.("Alcohol (%)");
nombreVar = "Grado Alcohólico";
unidad = "% Vol";
colorBarra = [0.85, 0.33, 0.10]; % Naranja profesional

% Cálculos
mu = mean(varData);
sigma = std(varData);

hold on;
% A. Histograma
h = histogram(varData, 15, 'Normalization', 'pdf', ...
    'FaceColor', colorBarra, 'FaceAlpha', 0.6, 'EdgeColor', 'w');

% B. Curva
limites = xlim();
x_fit = linspace(limites(1), limites(2), 200);
y_fit = normpdf(x_fit, mu, sigma);
plot(x_fit, y_fit, 'Color', [0.2 0.2 0.2], 'LineStyle', '--', 'LineWidth', 2);

% C. Línea Media
xline(mu, 'Color', 'b', 'LineWidth', 1.5, 'LineStyle', '-');

% D. Caja de Estadísticas
% Nota: Ajustamos la posición 'dim' para el segundo subplot
dim2 = [0.58 0.75 0.3 0.1]; 
str = {sprintf('Media (\\mu): %.2f %s', mu, unidad), ...
       sprintf('Desv. Est (\\sigma): %.2f', sigma), ...
       sprintf('N: %d', length(varData))};
annotation('textbox', dim2, 'String', str, 'FitBoxToText', 'on', ...
           'BackgroundColor', 'w', 'FaceAlpha', 0.8, 'EdgeColor', 'k');

% Decoración
title(['Distribución de ' char(nombreVar)], 'FontSize', 12, 'FontWeight', 'bold');
xlabel([char(nombreVar) ' (' char(unidad) ')']);
ylabel('Densidad de Probabilidad');
grid on; grid minor;
legend({'Histograma', 'Curva Normal', 'Media'}, 'Location', 'northeast');
hold off;