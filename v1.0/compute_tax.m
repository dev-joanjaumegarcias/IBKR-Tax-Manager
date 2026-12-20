function impuesto = compute_tax(base)

    if base <= 0
        impuesto = 0;
        return;
    end

    tramos = [6000,50000,200000,300000,Inf]; tipos = [0.19,0.21,0.23,0.27,0.30];
    impuesto = 0;
    limite_anterior = 0;

    for k = 1:length(tramos)

        base_tramo = min(base,tramos(k))-limite_anterior;

        if base_tramo > 0
            impuesto = impuesto+base_tramo*tipos(k);
        end

        limite_anterior = tramos(k);

        if base <= tramos(k)
            break;
        end
    end
end
