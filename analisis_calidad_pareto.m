%% PARETO DE DEFECTOS
clc; clear; close all;
warning('off', 'MATLAB:table:ModifiedAndSavedVarnames');
disp('Cargando archivos Excel...');
try
    dataVino = readtable('wine.xlsx'); 
    fprintf(' -> Vinos cargados: %d filas.\n', height(dataVino));
    opts = detectImportOptions('LimitesE.xlsx');
    opts.VariableNamingRule = 'preserve';
    dataLimites = readtable('LimitesE.xlsx', opts);
    fprintf(' -> Límites cargados: %d variables a analizar.\n', height(dataLimites));
catch ME
    errordlg(['Error leyendo archivos: ' ME.message], 'Error de Carga');
    return;
end
%% ANÁLISIS DE ESPECIFICACIONES
nombresInsumos = dataLimites{:, 1}; 
vecLEI = dataLimites{:, 2};
vecLES = dataLimites{:, 3};
numVars = length(nombresInsumos);
conteoDefectos = zeros(numVars, 1);
nombresGrafico = cell(numVars, 1);

fprintf('\n--- DETALLE DE MEDICIÓN ---\n');
fprintf('%-25s | %-10s | %-10s | %s\n', 'Insumo', 'LEI', 'LES', 'Defectos');
fprintf('----------------------------------------------------------------\n');

for i = 1:numVars
    nombreReal = char(nombresInsumos(i));
    lei = vecLEI(i);
    les = vecLES(i);
    nombresGrafico{i} = nombreReal; 
    % --- BÚSQUEDA INTELIGENTE DE COLUMNA ---
    colsVino = dataVino.Properties.VariableNames;
    idxEncontrado = 0;
    nombreMetaLimpio = lower(regexprep(nombreReal, '[^a-zA-Z0-9]', ''));
    for j = 1:length(colsVino)
        nombreColLimpio = lower(regexprep(colsVino{j}, '[^a-zA-Z0-9]', ''));
        if strcmp(nombreMetaLimpio, nombreColLimpio)
            idxEncontrado = j;
            break;
        end
    end
    % --- CÁLCULO DE DEFECTOS ---
    if idxEncontrado > 0
        datos = dataVino{:, idxEncontrado};
        esDefecto = (datos < lei) | (datos > les);
        totalDefectos = sum(esDefecto);
        conteoDefectos(i) = totalDefectos; 
        fprintf('%-25s | %-10.2f | %-10.2f | %d\n', nombreReal, lei, les, totalDefectos);
    else
        fprintf('%-25s | NO ENCONTRADO EN BASE DE DATOS\n', nombreReal);
        % conteoDefectos(i) se queda en 0 por defecto
    end
end
%% DIAGRAMA DE PARETO Y CÁLCULO DE PORCENTAJES
mask = conteoDefectos > 0;
defectosFinal = conteoDefectos(mask);
nombresFinal = nombresGrafico(mask); 
nombresFinal = string(nombresFinal); % Convertir celdas a string array para graficar
if isempty(defectosFinal)
    msgbox('¡Proceso perfecto! No hay defectos.', 'Resultado');
else
    % TOTAL DE DEFECTOS 
    sumaTotalDefectos = sum(defectosFinal);
    % PORCENTAJE INDIVIDUAL
    porcentajes = (defectosFinal / sumaTotalDefectos) * 100;
    % Ordenar todo de mayor a menor
    [sortedDefectos, idx] = sort(defectosFinal, 'descend');
    sortedNombres = nombresFinal(idx);
    sortedPorcentajes = porcentajes(idx);
    % Porcentaje acumulado
    acumulado = cumsum(sortedPorcentajes);
    % Tabla Resumen con Porcentajes
    T = table(sortedNombres, sortedDefectos, sortedPorcentajes, acumulado, ...
        'VariableNames', {'Causa_Insumo', 'Cantidad_Defectos', 'Porcentaje_Contribucion', 'Porcentaje_Acumulado'});

    disp(' ');
    disp('=== TABLA DE PARETO (Defectos y Porcentajes) ===');
    disp('Nota: La columna "Porcentaje_Contribucion" es (Defectos / Total) * 100');
    disp(T);
    % Graficar
    figure('Name', 'Diagrama de Pareto', 'Color', 'w');
    pareto(defectosFinal, nombresFinal);
    title(sprintf('Pareto de Defectos (Total: %d)', sumaTotalDefectos));
    xlabel('Insumo (Causa)');
    ylabel('Frecuencia de Defectos');
    grid on;
    fprintf('\n>>> CONCLUSIÓN: El insumo "%s" aporta el %.2f%% del total de defectos.\n', ...
        sortedNombres(1), sortedPorcentajes(1));
end