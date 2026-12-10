-- ============================================================================
-- FUNCIONES
-- ============================================================================

-- F1: suma de subtotales de una venta
CREATE OR REPLACE FUNCTION fn_total_venta(p_id_venta INTEGER)
RETURNS NUMERIC(12,2)
LANGUAGE sql STABLE
AS $$
    SELECT COALESCE(SUM(subtotal), 0)::NUMERIC(12,2)
    FROM detalle_venta
    WHERE id_venta = p_id_venta;
$$;

-- F2: descuento segun el monto (>= 5000: 10%, >= 2000: 5%, otro: 0%)
CREATE OR REPLACE FUNCTION fn_calcular_descuento(p_monto NUMERIC)
RETURNS NUMERIC(12,2)
LANGUAGE plpgsql IMMUTABLE
AS $$
DECLARE
    v_tasa NUMERIC;
BEGIN
    IF p_monto IS NULL OR p_monto < 0 THEN
        RAISE EXCEPTION 'Monto invalido: %', p_monto;
    END IF;

    IF p_monto >= 5000 THEN
        v_tasa := 0.10;
    ELSIF p_monto >= 2000 THEN
        v_tasa := 0.05;
    ELSE
        v_tasa := 0;
    END IF;

    RETURN ROUND(p_monto * v_tasa, 2);
END;
$$;

-- F3: total pagado (neto) por un cliente en ventas COMPLETADAS
CREATE OR REPLACE FUNCTION fn_total_comprado_cliente(p_id_cliente INTEGER)
RETURNS NUMERIC(12,2)
LANGUAGE sql STABLE
AS $$
    SELECT COALESCE(SUM(total - descuento), 0)::NUMERIC(12,2)
    FROM ventas
    WHERE id_cliente = p_id_cliente
      AND estado = 'COMPLETADA';
$$;

-- F4: anios completos de antiguedad de un empleado
CREATE OR REPLACE FUNCTION fn_antiguedad_empleado(p_id_empleado INTEGER)
RETURNS INTEGER
LANGUAGE sql STABLE
AS $$
    SELECT EXTRACT(YEAR FROM age(CURRENT_DATE, fecha_ingreso))::INTEGER
    FROM empleados
    WHERE id_empleado = p_id_empleado;
$$;

-- F5: productos activos con stock por debajo del minimo (devuelve una tabla)
CREATE OR REPLACE FUNCTION fn_productos_bajo_stock()
RETURNS TABLE (id_producto INTEGER, nombre VARCHAR, stock INTEGER,
               stock_minimo INTEGER, faltante INTEGER)
LANGUAGE sql STABLE
AS $$
    SELECT p.id_producto, p.nombre, p.stock, p.stock_minimo,
           (p.stock_minimo - p.stock)
    FROM productos p
    WHERE p.activo AND p.stock < p.stock_minimo
    ORDER BY (p.stock_minimo - p.stock) DESC, p.id_producto;
$$;

