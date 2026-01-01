%% ANÁLISIS DE PARETO DE DEFECTOS (Versión Excel)
clc; clear; close all;

% Desactivar advertencia de nombres de columnas modificados
warning('off', 'MATLAB:table:ModifiedAndSavedVarnames');

%% 1. CARGA DE ARCHIVOS EXCEL
disp('Cargando archivos Excel...');

try
    % Leemos la base de vinos
    dataVino = readtable('wine.xlsx');
    fprintf(' -> Vinos cargados: %d filas.\n', height(dataVino));
    
    % Leemos los límites (Preservamos nombres originales para el gráfico)
    opts = detectImportOptions('LimitesE.xlsx');
    opts.VariableNamingRule = 'preserve';
    dataLimites = readtable('LimitesE.xlsx', opts);
    fprintf(' -> Límites cargados: %d variables a analizar.\n', height(dataLimites));
    
catch ME
    errordlg(['Error leyendo archivos: ' ME.message], 'Error de Carga');
    return;
end

%% 2. ANÁLISIS DE ESPECIFICACIONES
% Asumimos estructura del Excel Límites: Col 1=Nombre, Col 2=LEI, Col 3=LES
nombresInsumos = dataLimites{:, 1}; 
vecLEI = dataLimites{:, 2};
vecLES = dataLimites{:, 3};

numVars = length(nombresInsumos);
conteoDefectos = zeros(numVars, 1);
nombresGrafico = {}; 

fprintf('\n--- DETALLE DE DEFECTOS ---\n');
fprintf('%-25s | %-10s | %-10s | %s\n', 'Insumo', 'LEI', 'LES', 'Defectos');
fprintf('----------------------------------------------------------------\n');

for i = 1:numVars
    nombreReal = char(nombresInsumos(i));
    lei = vecLEI(i);
    les = vecLES(i);
    
    % --- BÚSQUEDA INTELIGENTE DE COLUMNA ---
    % Compara el nombre del insumo con las columnas del vino ignorando mayúsculas/espacios
    colsVino = dataVino.Properties.VariableNames;
    idxEncontrado = 0;
    
    nombreMetaLimpio = lower(regexprep(nombreReal, '[^a-zA-Z0-9]', '')); % Quita espacios y signos
    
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
        
        % Un defecto es: Menor que el límite inferior O Mayor que el superior
        esDefecto = (datos < lei) | (datos > les);
        totalDefectos = sum(esDefecto);
        
        conteoDefectos(i) = totalDefectos;
        nombresGrafico{end+1} = nombreReal;
        
        fprintf('%-25s | %-10.2f | %-10.2f | %d\n', nombreReal, lei, les, totalDefectos);
    else
        fprintf('%-25s | NO ENCONTRADO EN BASE DE DATOS\n', nombreReal);
        % Si no está en la base, no lo agregamos al gráfico
    end
end

%% 3. DIAGRAMA DE PARETO
% Filtramos solo los que tienen defectos > 0 para que el gráfico sea limpio
mask = conteoDefectos > 0;
defectosFinal = conteoDefectos(mask);
nombresFinal = nombresGrafico(mask); % Aseguramos dimensión correcta
% Convertimos nombres a string array para la función pareto
nombresFinal = string(nombresFinal);

if isempty(defectosFinal)
    msgbox('¡Proceso perfecto! No hay defectos fuera de especificación.', 'Resultado');
else
    % Ordenar datos de mayor a menor (necesario para reporte tabular, pareto lo hace solo graficamente)
    [sortedDefectos, idx] = sort(defectosFinal, 'descend');
    sortedNombres = nombresFinal(idx);

    % Mostrar Tabla Resumen
    T = table(sortedNombres', sortedDefectos, 'VariableNames', {'Causa_Insumo', 'Cantidad_Defectos'});
    disp(' ');
    disp('TOP PROBLEMAS (Ordenados):');
    disp(T);

    % Graficar
    figure('Name', 'Diagrama de Pareto', 'Color', 'w');
    pareto(defectosFinal, nombresFinal);
    
    title('Diagrama de Pareto: Defectos por Insumo (Fuera de Especificación)');
    xlabel('Insumo');
    ylabel('Frecuencia de Defectos');
    grid on;
    
    % Conclusión automática en consola
    fprintf('\n>>> CONCLUSIÓN: El insumo "%s" es la causa principal.\n', sortedNombres(1));
end