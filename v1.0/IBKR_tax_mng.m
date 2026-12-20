
clear; clc;

T0 = readtable('example_list.csv'); header = 9; T0(1:header,:) = [];
name_vect = {'Statement','Header','Date','Account','Description','TransactionType','Symbol','Quantity','Price','PriceCurrency','GrossAmount','Commission','NetAmount'};
T0.Properties.VariableNames = name_vect;

%% PROCESAMIENTO DE OPERACIONES

nombres = T0.Properties.VariableNames;
posFecha = find(ismember(lower(nombres),{'datetime','date','fecha','tradedate','dateandtime'}),1);

if isempty(posFecha)
    error('No se encuentra la columna de fecha.');
end

Fecha = T0.(nombres{posFecha});

if ~isdatetime(Fecha)
    Fecha = datetime(string(Fecha),'InputFormat','yyyy-MM-dd');
end

Accion = string(T0.TransactionType);

idx_validos = strcmpi(Accion,'Buy') | strcmpi(Accion,'Sell');

T0 = T0(idx_validos,:);
Fecha = Fecha(idx_validos);
Accion = Accion(idx_validos);

T = table();

T.Fecha = Fecha;
T.Ticker = string(T0.Symbol);
T.Accion = Accion;
T.Cantidad = abs(T0.Quantity);

idx_sell = strcmpi(T.Accion,'Sell');
T.Cantidad(idx_sell) = -T.Cantidad(idx_sell);

T.Precio = T0.Price;
T.Divisa = string(T0.PriceCurrency);
T.GrossAmount = T0.GrossAmount;
T.Comision = T0.Commission;
T.Neto = T0.NetAmount;

idx_validos = T.Ticker ~= "" & T.Divisa ~= "" & T.Divisa ~= "-";

T = T(idx_validos,:);
T = sortrows(T,{'Divisa','Ticker','Fecha'});

%% TRADES CERRADOS POR DIVISA

N = height(T);
divisas = unique(T.Divisa);
TablaResultados_Global = table();

for d = 1:length(divisas)

    divisa_actual = divisas(d);
    idx_divisa = T.Divisa == divisa_actual;
    TD = T(idx_divisa,:);
    tickers = unique(TD.Ticker);

    TradeID_Global = strings(0,1);
    Ticker_Global = strings(0,1);
    FechaEntrada_Global = NaT(0,1);
    FechaSalida_Global = NaT(0,1);
    Resultado_Global = [];
    ResultadoPct_Global = [];

    fprintf('\n====================================\n');
    fprintf('DIVISA: %s\n',divisa_actual);
    fprintf('====================================\n');

    for t = 1:length(tickers)

        ticker_actual = tickers(t);
        idx = TD.Ticker == ticker_actual;
        TT = TD(idx,:);
        TT = sortrows(TT,'Fecha');

        posicion = 0;
        trade_counter = 1;
        trade_actual = [];
        tabla_output = {};

        for k = 1:height(TT)

            cantidad = TT.Cantidad(k);
            accion = TT.Accion(k);

            trade_actual = [trade_actual; k];
            posicion = posicion + cantidad;

            if abs(posicion) < 1e-10

                TradeTable = TT(trade_actual,:);
                TradeID = sprintf('%s%d',ticker_actual,trade_counter);
                fecha_entrada = min(TradeTable.Fecha);
                fecha_salida = max(TradeTable.Fecha);
                resultado_trade = sum(TradeTable.Neto);
                idx_compras = strcmpi(TradeTable.Accion,'Buy');
                capital_invertido = abs(sum(TradeTable.Neto(idx_compras)));

                rentabilidad_pct = 0;

                if capital_invertido > 0
                    rentabilidad_pct = (resultado_trade/capital_invertido)*100;
                end

                TradeTable.TradeID = repmat(string(TradeID),height(TradeTable),1);
                TradeTable.FechaEntrada = repmat(fecha_entrada,height(TradeTable),1);
                TradeTable.FechaSalida = repmat(fecha_salida,height(TradeTable),1);

                TradeTable = removevars(TradeTable,{'Neto'});

                fila_total = TradeTable(1,:);

                fila_total.Fecha = NaT;
                fila_total.Ticker = "";
                fila_total.Accion = "TOTAL TRADE";
                fila_total.Cantidad = NaN;
                fila_total.Precio = NaN;
                fila_total.GrossAmount = resultado_trade;
                fila_total.Comision = sum(TT.Comision(trade_actual),'omitnan');
                fila_total.Divisa = divisa_actual;

                TradeTable = [TradeTable; fila_total];

                tabla_output{end+1} = TradeTable;

                TradeID_Global(end+1,1) = string(TradeID);
                Ticker_Global(end+1,1) = ticker_actual;
                FechaEntrada_Global(end+1,1) = fecha_entrada;
                FechaSalida_Global(end+1,1) = fecha_salida;
                Resultado_Global(end+1) = resultado_trade;
                ResultadoPct_Global(end+1) = rentabilidad_pct;

                trade_counter = trade_counter+1;
                trade_actual = [];

            end

        end

        TablaTicker = table();

        for k = 1:length(tabla_output)
            TablaTicker = [TablaTicker; tabla_output{k}];
        end

        if ~isempty(TablaTicker)

            nombre_archivo = sprintf('%s_%s_RESULTADOS.xlsx',ticker_actual,divisa_actual);
            writetable(TablaTicker,nombre_archivo);

        end

    end

    %% RESUMEN DE LA DIVISA

    if isempty(Resultado_Global)
        fprintf('Sin trades cerrados en %s. No se genera tabla.\n',divisa_actual);
        continue;
    end

    TablaResultados = table(TradeID_Global,Ticker_Global, FechaEntrada_Global,FechaSalida_Global, Resultado_Global',ResultadoPct_Global', 'VariableNames',{'TradeID','Ticker','FechaEntrada', 'FechaSalida','ResultadoBruto','RentabilidadPct'});

    Total_Bruto = sum(Resultado_Global);

    idx_compras = strcmpi(TD.Accion,'Buy');
    capital_total = abs(sum(TD.Neto(idx_compras)));

    Rentabilidad_Global = 0;

    if capital_total > 0
        Rentabilidad_Global = (Total_Bruto/capital_total)*100;
    end

    FilaTotal = table("TOTAL","",NaT,NaT,Total_Bruto, Rentabilidad_Global, 'VariableNames',TablaResultados.Properties.VariableNames);
    TablaResultados = [TablaResultados; FilaTotal];
    TablaResultados.Divisa = repmat(divisa_actual,height(TablaResultados),1);
    nombre_global = sprintf('TABLA_RESULTADOS_%s.xlsx',divisa_actual);
    writetable(TablaResultados,nombre_global);

    TablaResultados_Global = [TablaResultados_Global; TablaResultados];

end

%% NORMALIZACION

divisa_modelo = ["EUR"; "USD"; "JPY"];
tipos_cmb = [1; 1.17; 180]; % Unidades de divisa por EUR

Total_Bruto_EUR = 0;

% Inicializar tabla de desglose
Concepto = strings(0,1);
Divisa = strings(0,1);
ImporteOriginal = zeros(0,1);
TipoCambio = zeros(0,1);
ImporteEUR = zeros(0,1);

for d = 1:length(divisa_modelo)

    divisa_actual = divisa_modelo(d);

    beneficio_divisa = 0;

    if ~isempty(TablaResultados_Global)

        idx = TablaResultados_Global.TradeID == "TOTAL" & ...
              TablaResultados_Global.Divisa == divisa_actual;

        if any(idx)
            beneficio_divisa = sum( ...
                TablaResultados_Global.ResultadoBruto(idx));
        end

    end

    tipo_cambio = tipos_cmb(d);
    beneficio_eur = beneficio_divisa/tipo_cambio;

    Total_Bruto_EUR = Total_Bruto_EUR + beneficio_eur;

    % Guardar desglose de cada divisa
    Concepto(end+1,1) = "Beneficio";
    Divisa(end+1,1) = divisa_actual;
    ImporteOriginal(end+1,1) = beneficio_divisa;
    TipoCambio(end+1,1) = tipo_cambio;
    ImporteEUR(end+1,1) = beneficio_eur;

    fprintf('%s: %.2f = %.2f EUR\n', ...
        divisa_actual,beneficio_divisa,beneficio_eur);

end

fprintf('\nBeneficio total normalizado: %.2f EUR\n', ...
    Total_Bruto_EUR);


%% IMPUESTOS

if ~isempty(TablaResultados_Global)

    Total_Bruto = Total_Bruto_EUR;
    Impuesto_Total = compute_tax(Total_Bruto);
    Resultado_Neto = Total_Bruto-Impuesto_Total;
    Tipo_Efectivo = 0;

    if Total_Bruto > 0
        Tipo_Efectivo = (Impuesto_Total/Total_Bruto)*100;
    end

    Concepto(end+1,1) = "BENEFICIO BRUTO TOTAL";
    Divisa(end+1,1) = "EUR";
    ImporteOriginal(end+1,1) = NaN;
    TipoCambio(end+1,1) = NaN;
    ImporteEUR(end+1,1) = Total_Bruto;

    Concepto(end+1,1) = "IMPUESTO COMPUTE_TAX";
    Divisa(end+1,1) = "EUR";
    ImporteOriginal(end+1,1) = NaN;
    TipoCambio(end+1,1) = NaN;
    ImporteEUR(end+1,1) = Impuesto_Total;

    Concepto(end+1,1) = "BENEFICIO NETO";
    Divisa(end+1,1) = "EUR";
    ImporteOriginal(end+1,1) = NaN;
    TipoCambio(end+1,1) = NaN;
    ImporteEUR(end+1,1) = Resultado_Neto;

    Concepto(end+1,1) = "TIPO EFECTIVO IMPUESTO (%)";
    Divisa(end+1,1) = "%";
    ImporteOriginal(end+1,1) = NaN;
    TipoCambio(end+1,1) = NaN;
    ImporteEUR(end+1,1) = Tipo_Efectivo;

    DesgloseImpuesto = table(Concepto,Divisa,ImporteOriginal,TipoCambio,ImporteEUR);
    writetable(DesgloseImpuesto,'DESGLOSE_IMPUESTO.xlsx');
    TablaResultados_Global.Neto = nan(height(TablaResultados_Global),1);
    idx_total = strcmp(TablaResultados_Global.TradeID,"TOTAL");
    TablaResultados_Global.Neto(idx_total) = Resultado_Neto;
    writetable(TablaResultados_Global, 'TABLA_RESULTADOS_GLOBAL_POR_DIVISA.xlsx');

    disp(TablaResultados_Global);
    disp(DesgloseImpuesto);

    fprintf('\n====================================\n');
    fprintf('        IMPUESTOS PROMEDIO\n');
    fprintf('====================================\n');
    fprintf('Ganancia bruta:       %.2f EUR\n',Total_Bruto);
    fprintf('Impuesto total:       %.2f EUR\n',Impuesto_Total);
    fprintf('Tipo efectivo:        %.2f %%\n',Tipo_Efectivo);
    fprintf('Ganancia neta:        %.2f EUR\n',Resultado_Neto);
    fprintf('====================================\n');

else

    fprintf('\nNo hay trades cerrados en ninguna divisa.\n');

end


%% POSICIONES ABIERTAS

PosicionesAbiertas = table();

for d = 1:length(divisas)

    divisa_actual = divisas(d);
    idx_divisa = T.Divisa == divisa_actual;
    TD = T(idx_divisa,:);
    tickers = unique(TD.Ticker);

    for t = 1:length(tickers)

        ticker_actual = tickers(t);
        idx = TD.Ticker == ticker_actual;
        TT = TD(idx,:);
        TT = sortrows(TT,'Fecha');

        posicion = 0;
        trade_actual = [];

        for k = 1:height(TT)

            cantidad = TT.Cantidad(k);
            trade_actual = [trade_actual; k];
            posicion = posicion+cantidad;

            if abs(posicion) < 1e-10
                trade_actual = [];
            end

        end

        if ~isempty(trade_actual)

            TradeOpen = TT(trade_actual,:);
            posicion_restante = posicion;

            idx_compras = strcmpi(TradeOpen.Accion,'Buy');
            capital_invertido = abs(sum(TradeOpen.Neto(idx_compras)));

            fila_abierta = table(ticker_actual,divisa_actual, ...
                posicion_restante,capital_invertido, ...
                'VariableNames',{'Ticker','Divisa', ...
                'PosicionAbierta','CapitalInvertido'});

            PosicionesAbiertas = [PosicionesAbiertas; fila_abierta];

        end
    end
end

writetable(PosicionesAbiertas,'POSICIONES_ABIERTAS.xlsx');
fprintf('\n====================================\n');
fprintf('POSICIONES ABIERTAS\n');
fprintf('====================================\n');
disp(PosicionesAbiertas);
