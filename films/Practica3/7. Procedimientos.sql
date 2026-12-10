-- ============================================================================
-- PROCEDIMIENTOS ALMACENADOS 
-- ============================================================================

-- P1: registrar un cliente validando el correo
CREATE OR REPLACE PROCEDURE sp_registrar_cliente(
    p_nombre   VARCHAR,
    p_apellido VARCHAR,
    p_ci       VARCHAR,
    p_email    VARCHAR,
    p_telefono VARCHAR DEFAULT NULL)
LANGUAGE plpgsql
AS $$
DECLARE
    v_id INTEGER;
BEGIN
    IF p_email IS NULL OR p_email NOT LIKE '%@%' THEN
        RAISE EXCEPTION 'Correo electronico invalido: %', p_email;
    END IF;

    INSERT INTO clientes (nombre, apellido, ci, email, telefono)
    VALUES (p_nombre, p_apellido, p_ci, p_email, p_telefono)
    RETURNING id_cliente INTO v_id;

    RAISE NOTICE 'Cliente registrado con id %', v_id;
END;
$$;

-- P2: abrir una venta PENDIENTE (devuelve el id por el parametro INOUT)
CREATE OR REPLACE PROCEDURE sp_crear_venta(
    p_id_cliente  INTEGER,
    p_id_empleado INTEGER,
    INOUT p_id_venta INTEGER DEFAULT NULL)
LANGUAGE plpgsql
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM clientes WHERE id_cliente = p_id_cliente) THEN
        RAISE EXCEPTION 'El cliente % no existe', p_id_cliente;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM empleados
                   WHERE id_empleado = p_id_empleado AND activo) THEN
        RAISE EXCEPTION 'El empleado % no existe o esta inactivo', p_id_empleado;
    END IF;

    INSERT INTO ventas (id_cliente, id_empleado)
    VALUES (p_id_cliente, p_id_empleado)
    RETURNING id_venta INTO p_id_venta;

    RAISE NOTICE 'Venta % creada (PENDIENTE)', p_id_venta;
END;
$$;

-- P3: agregar un producto a una venta pendiente
--     (el precio, el control de stock y el total los resuelven los triggers)
CREATE OR REPLACE PROCEDURE sp_agregar_producto_venta(
    p_id_venta    INTEGER,
    p_id_producto INTEGER,
    p_cantidad    INTEGER)
LANGUAGE plpgsql
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM ventas
                   WHERE id_venta = p_id_venta AND estado = 'PENDIENTE') THEN
        RAISE EXCEPTION 'La venta % no existe o no esta PENDIENTE', p_id_venta;
    END IF;

    INSERT INTO detalle_venta (id_venta, id_producto, cantidad)
    VALUES (p_id_venta, p_id_producto, p_cantidad);

    RAISE NOTICE 'Producto % x % agregado a la venta %',
                 p_id_producto, p_cantidad, p_id_venta;
END;
$$;

-- P4: completar una venta aplicando el descuento (SECURITY DEFINER: el vendedor
--     no tiene UPDATE directo sobre ventas, solo puede cerrar ventas con este procedimiento)
CREATE OR REPLACE PROCEDURE sp_completar_venta(p_id_venta INTEGER)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_estado    VARCHAR(12);
    v_total     NUMERIC(12,2);
    v_descuento NUMERIC(12,2);
BEGIN
    SELECT estado, total INTO v_estado, v_total
    FROM ventas WHERE id_venta = p_id_venta FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La venta % no existe', p_id_venta;
    END IF;
    IF v_estado <> 'PENDIENTE' THEN
        RAISE EXCEPTION 'La venta % no esta PENDIENTE (estado actual: %)', p_id_venta, v_estado;
    END IF;
    IF v_total <= 0 THEN
        RAISE EXCEPTION 'La venta % no tiene productos', p_id_venta;
    END IF;

    v_descuento := fn_calcular_descuento(v_total);

    UPDATE ventas
       SET descuento = v_descuento,
           estado    = 'COMPLETADA'
     WHERE id_venta = p_id_venta;

    RAISE NOTICE 'Venta % completada. Total: %, descuento: %, a pagar: %',
                 p_id_venta, v_total, v_descuento, v_total - v_descuento;
END;
$$;

-- P5: anular una venta devolviendo el stock (SECURITY DEFINER por la misma razon)
CREATE OR REPLACE PROCEDURE sp_anular_venta(p_id_venta INTEGER)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_estado VARCHAR(12);
BEGIN
    SELECT estado INTO v_estado
    FROM ventas WHERE id_venta = p_id_venta FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La venta % no existe', p_id_venta;
    END IF;
    IF v_estado = 'ANULADA' THEN
        RAISE EXCEPTION 'La venta % ya esta ANULADA', p_id_venta;
    END IF;

    UPDATE productos p
       SET stock = p.stock + d.cantidad
      FROM detalle_venta d
     WHERE d.id_venta = p_id_venta
       AND d.id_producto = p.id_producto;

    UPDATE ventas SET estado = 'ANULADA' WHERE id_venta = p_id_venta;

    RAISE NOTICE 'Venta % anulada y stock devuelto al inventario', p_id_venta;
END;
$$;