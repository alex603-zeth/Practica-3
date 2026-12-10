-- ============================================================================
-- DISPARADORES
-- ============================================================================

-- T1: control de stock sobre detalle_venta (INSERT / UPDATE / DELETE)

CREATE OR REPLACE FUNCTION fn_trg_control_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_estado VARCHAR(12);
    v_stock  INTEGER;
    v_precio NUMERIC(10,2);
    v_activo BOOLEAN;
    v_dif    INTEGER;
BEGIN
    IF TG_OP = 'DELETE' THEN
        SELECT estado INTO v_estado FROM ventas WHERE id_venta = OLD.id_venta;
        IF NOT FOUND THEN
            RETURN OLD;   -- la venta completa se esta eliminando (borrado en cascada)
        END IF;
        IF v_estado <> 'PENDIENTE' THEN
            RAISE EXCEPTION 'No se pueden quitar productos de la venta % (estado %)',
                            OLD.id_venta, v_estado;
        END IF;
        UPDATE productos SET stock = stock + OLD.cantidad
         WHERE id_producto = OLD.id_producto;
        RETURN OLD;
    END IF;

    SELECT estado INTO v_estado FROM ventas WHERE id_venta = NEW.id_venta;
    IF v_estado IS DISTINCT FROM 'PENDIENTE' THEN
        RAISE EXCEPTION 'La venta % no existe o no esta PENDIENTE (estado: %)',
                        NEW.id_venta, COALESCE(v_estado, 'inexistente');
    END IF;

    IF TG_OP = 'UPDATE' THEN
        IF NEW.id_venta <> OLD.id_venta OR NEW.id_producto <> OLD.id_producto THEN
            RAISE EXCEPTION 'Solo se permite modificar la cantidad de un detalle';
        END IF;
        v_dif := NEW.cantidad - OLD.cantidad;
    ELSE
        v_dif := NEW.cantidad;
    END IF;

    SELECT stock, precio, activo INTO v_stock, v_precio, v_activo
    FROM productos WHERE id_producto = NEW.id_producto FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El producto % no existe', NEW.id_producto;
    END IF;
    IF TG_OP = 'INSERT' AND NOT v_activo THEN
        RAISE EXCEPTION 'El producto % esta inactivo', NEW.id_producto;
    END IF;
    IF v_stock < v_dif THEN
        RAISE EXCEPTION 'Stock insuficiente del producto %: disponible %, solicitado %',
                        NEW.id_producto, v_stock, v_dif;
    END IF;

    IF TG_OP = 'INSERT' AND NEW.precio_unitario IS NULL THEN
        NEW.precio_unitario := v_precio;
    END IF;

    UPDATE productos SET stock = stock - v_dif WHERE id_producto = NEW.id_producto;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_detalle_control_stock
BEFORE INSERT OR UPDATE OR DELETE ON detalle_venta
FOR EACH ROW EXECUTE FUNCTION fn_trg_control_stock();

-- T2: recalcular ventas.total cada vez que cambia el detalle
CREATE OR REPLACE FUNCTION fn_trg_recalcular_total()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        UPDATE ventas SET total = fn_total_venta(NEW.id_venta)
         WHERE id_venta = NEW.id_venta;
    END IF;
    IF TG_OP = 'DELETE' OR (TG_OP = 'UPDATE' AND OLD.id_venta <> NEW.id_venta) THEN
        UPDATE ventas SET total = fn_total_venta(OLD.id_venta)
         WHERE id_venta = OLD.id_venta;
    END IF;
    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_detalle_recalcular_total
AFTER INSERT OR UPDATE OR DELETE ON detalle_venta
FOR EACH ROW EXECUTE FUNCTION fn_trg_recalcular_total();

-- T3: auditar los cambios de precio de productos
CREATE OR REPLACE FUNCTION fn_trg_auditar_precio()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
    INSERT INTO auditoria (tabla, operacion, descripcion)
    VALUES ('productos', 'UPDATE',
            format('Producto %s (%s): precio %s -> %s',
                   NEW.id_producto, NEW.nombre, OLD.precio, NEW.precio));
    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_productos_auditar_precio
AFTER UPDATE OF precio ON productos
FOR EACH ROW
WHEN (OLD.precio IS DISTINCT FROM NEW.precio)
EXECUTE FUNCTION fn_trg_auditar_precio();

-- T4: impedir que se reduzca el salario de un empleado
CREATE OR REPLACE FUNCTION fn_trg_proteger_salario()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'No se permite reducir el salario del empleado % (de % a %)',
                    OLD.id_empleado, OLD.salario, NEW.salario;
END;
$$;

CREATE TRIGGER trg_empleados_proteger_salario
BEFORE UPDATE OF salario ON empleados
FOR EACH ROW
WHEN (NEW.salario < OLD.salario)
EXECUTE FUNCTION fn_trg_proteger_salario();

-- T5: puntos de fidelidad (1 punto por cada 10 Bs netos) y registro del cambio de estado
CREATE OR REPLACE FUNCTION fn_trg_puntos_cliente()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_puntos INTEGER;
BEGIN
    v_puntos := FLOOR((NEW.total - NEW.descuento) / 10)::INTEGER;

    IF NEW.estado = 'COMPLETADA' THEN
        UPDATE clientes SET saldo_puntos = saldo_puntos + v_puntos
         WHERE id_cliente = NEW.id_cliente;
    ELSIF OLD.estado = 'COMPLETADA' AND NEW.estado = 'ANULADA' THEN
        UPDATE clientes SET saldo_puntos = GREATEST(saldo_puntos - v_puntos, 0)
         WHERE id_cliente = NEW.id_cliente;
    END IF;

    INSERT INTO auditoria (tabla, operacion, descripcion)
    VALUES ('ventas', 'UPDATE',
            format('Venta %s: estado %s -> %s (total %s, descuento %s)',
                   NEW.id_venta, OLD.estado, NEW.estado, NEW.total, NEW.descuento));
    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_ventas_puntos_cliente
AFTER UPDATE OF estado ON ventas
FOR EACH ROW
WHEN (OLD.estado IS DISTINCT FROM NEW.estado)
EXECUTE FUNCTION fn_trg_puntos_cliente();