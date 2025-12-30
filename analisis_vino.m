%% 1. Carga y Limpieza de Datos
clc; clear; close all;

% Cargar datos (asegúrate de que el archivo csv esté en la misma carpeta)
try
    data = readtable('wine.xlsx', 'Sheet', 1); % Si es Excel real
catch
    data = readtable('wine.quality.csv'); % Si es el CSV
end

% Eliminar duplicados (equivalente a drop_duplicates en Python)
data = unique(data, 'rows');

% Renombrar columnas para evitar problemas con espacios y puntos
% MATLAB prefiere nombres sin espacios
oldNames = data.Properties.VariableNames;
newNames = lower(regexprep(oldNames, {'\.', ' '}, '_'));
data.Properties.VariableNames = newNames;

% Mostrar las primeras filas
disp('Primeras filas de la data cargada:');
disp(head(data));

%% 2. Preparación del Modelo
% Separar predictores (X) y respuesta (y)
% Asumimos que la última columna es 'quality'
y = data.quality;
X = removevars(data, 'quality');

%% 3. Regresión Stepwise (El núcleo del análisis)
% 'stepwiselm' empieza con un modelo constante y añade/quita variables
% basándose en el criterio de información o p-value.
disp('------------------------------------------------');
disp('Iniciando selección automática de variables (Stepwise)...');
disp('------------------------------------------------');

mdl = stepwiselm(X, y, 'Upper', 'linear', 'PEnter', 0.05, 'PRemove', 0.10);

%% 4. Resultados y Visualización
disp('------------------------------------------------');
disp('Resumen del Modelo Final MATLAB:');
disp(mdl);

% Gráfico 1: Importancia de los predictores en este modelo
figure('Name', 'Evaluación del Modelo Stepwise');
subplot(2,1,1);
plot(mdl);
title('Ajuste Visual del Modelo Stepwise');
grid on;

% Gráfico 2: Residuos (para validar normalidad)
subplot(2,1,2);
plotResiduals(mdl, 'probability');
title('Probabilidad Normal de Residuos');
grid on;

% Cálculo manual del R^2 (aunque mdl ya lo muestra)
R2 = mdl.Rsquared.Ordinary;
fprintf('El R^2 final obtenido en MATLAB es: %.4f\n', R2);