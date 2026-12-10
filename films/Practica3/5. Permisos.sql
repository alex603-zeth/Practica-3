
-- ============================================================================
-- 7. PERMISOS
-- ============================================================================

-- Base comun: nadie hereda permisos por ser PUBLIC
REVOKE ALL ON DATABASE tienda_tecnologia FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL ROUTINES IN SCHEMA public FROM PUBLIC;

GRANT CONNECT ON DATABASE tienda_tecnologia
    TO rol_admin, rol_gerente, rol_vendedor, rol_almacen, rol_auditor;
GRANT USAGE ON SCHEMA public
    TO rol_admin, rol_gerente, rol_vendedor, rol_almacen, rol_auditor;

-- CONFIGURACION 1: ADMINISTRADOR -> todos los privilegios
GRANT ALL PRIVILEGES ON DATABASE tienda_tecnologia TO rol_admin;
GRANT ALL PRIVILEGES ON SCHEMA public TO rol_admin;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO rol_admin;
GRANT ALL PRIVILEGES ON ALL ROUTINES IN SCHEMA public TO rol_admin;

-- CONFIGURACION 2: GERENTE -> lee todo, administra catalogo, pero NO borra productos
GRANT SELECT ON ALL TABLES IN SCHEMA public TO rol_gerente;
GRANT INSERT, UPDATE, DELETE ON productos, categorias, proveedores TO rol_gerente;
GRANT UPDATE ON ventas, empleados TO rol_gerente;
GRANT EXECUTE ON ALL FUNCTIONS  IN SCHEMA public TO rol_gerente;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA public TO rol_gerente;
REVOKE DELETE ON productos FROM rol_gerente;

-- CONFIGURACION 3: VENDEDOR -> opera ventas y clientes; no ve salarios ni anula ventas
GRANT SELECT ON productos, categorias, clientes, ventas, detalle_venta TO rol_vendedor;
GRANT INSERT, UPDATE ON clientes TO rol_vendedor;
GRANT INSERT ON ventas TO rol_vendedor;
GRANT INSERT, UPDATE, DELETE ON detalle_venta TO rol_vendedor;
GRANT SELECT (id_empleado, nombre, apellido, cargo, activo) ON empleados TO rol_vendedor;
GRANT EXECUTE ON ALL FUNCTIONS  IN SCHEMA public TO rol_vendedor;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA public TO rol_vendedor;
REVOKE EXECUTE ON PROCEDURE sp_anular_venta(INTEGER) FROM rol_vendedor;

-- CONFIGURACION 4: ALMACEN -> solo inventario y proveedores; sin acceso a ventas ni personal
GRANT SELECT ON ALL TABLES IN SCHEMA public TO rol_almacen;
REVOKE SELECT ON clientes, ventas, detalle_venta, empleados, auditoria FROM rol_almacen;
GRANT UPDATE (stock, stock_minimo, activo) ON productos TO rol_almacen;
GRANT INSERT, UPDATE ON proveedores TO rol_almacen;
GRANT EXECUTE ON FUNCTION fn_productos_bajo_stock() TO rol_almacen;

-- CONFIGURACION 5: AUDITOR -> solo lectura; en empleados no puede ver el salario
GRANT SELECT ON ALL TABLES IN SCHEMA public TO rol_auditor;
REVOKE SELECT ON empleados FROM rol_auditor;
GRANT SELECT (id_empleado, nombre, apellido, cargo, fecha_ingreso, email, activo)
    ON empleados TO rol_auditor;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO rol_auditor;

