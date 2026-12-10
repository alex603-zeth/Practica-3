-- ============================================================================
-- 8. PRUEBAS DE EJECUCION
-- ============================================================================
\echo
\echo '################################################################'
\echo '# 8.0 DATOS: registros por tabla (minimo 10)'
\echo '################################################################'
SELECT 'categorias' AS tabla, COUNT(*) AS registros FROM categorias
UNION ALL SELECT 'proveedores',   COUNT(*) FROM proveedores
UNION ALL SELECT 'productos',     COUNT(*) FROM productos
UNION ALL SELECT 'clientes',      COUNT(*) FROM clientes
UNION ALL SELECT 'empleados',     COUNT(*) FROM empleados
UNION ALL SELECT 'ventas',        COUNT(*) FROM ventas
UNION ALL SELECT 'detalle_venta', COUNT(*) FROM detalle_venta
UNION ALL SELECT 'auditoria',     COUNT(*) FROM auditoria
ORDER BY tabla;

\echo
\echo '################################################################'
\echo '# 8.1 FUNCIONES ALMACENADAS'
\echo '################################################################'

\echo '--- F1 fn_total_venta: debe coincidir con ventas.total'
SELECT id_venta, total AS total_guardado, fn_total_venta(id_venta) AS total_funcion,
       (total = fn_total_venta(id_venta)) AS coincide
FROM ventas ORDER BY id_venta;

\echo '--- F2 fn_calcular_descuento: 400 -> 0, 2500 -> 125, 6080 -> 608, 0 -> 0'
SELECT m AS monto, fn_calcular_descuento(m) AS descuento
FROM (VALUES (400::NUMERIC), (2500), (6080), (0)) AS t(m);
\echo '--- F2 con monto negativo (se espera ERROR)'
SELECT fn_calcular_descuento(-10);

\echo '--- F3 fn_total_comprado_cliente (la venta 7 del cliente 7 esta ANULADA, no cuenta)'
SELECT id_cliente, nombre || ' ' || apellido AS cliente,
       fn_total_comprado_cliente(id_cliente) AS total_comprado
FROM clientes ORDER BY id_cliente;

\echo '--- F4 fn_antiguedad_empleado (anios completos a la fecha actual)'
SELECT id_empleado, nombre || ' ' || apellido AS empleado, fecha_ingreso,
       fn_antiguedad_empleado(id_empleado) AS anios
FROM empleados ORDER BY id_empleado;

\echo '--- F5 fn_productos_bajo_stock (HP Pavilion 8<10 e iPhone 6<8)'
SELECT * FROM fn_productos_bajo_stock();

\echo
\echo '################################################################'
\echo '# 8.2 PROCEDIMIENTOS ALMACENADOS (ejecutados como u_vendedor / u_gerente)'
\echo '################################################################'
\c tienda_tecnologia u_vendedor

\echo '--- P1 sp_registrar_cliente: caso correcto'
CALL sp_registrar_cliente('Rodrigo', 'Quispe', '8899001', 'rodrigo.quispe@mail.com', '72000011');
\echo '--- P1 correo invalido (se espera ERROR)'
CALL sp_registrar_cliente('Test', 'Correo', '1000001', 'correo-sin-arroba', NULL);
\echo '--- P1 CI duplicada (se espera ERROR)'
CALL sp_registrar_cliente('Otro', 'Cliente', '8899001', 'otro@mail.com', NULL);
SELECT id_cliente, nombre, apellido, ci, saldo_puntos FROM clientes WHERE ci = '8899001';

\echo '--- P2 sp_crear_venta: cliente 11 atendido por el empleado 2'
CALL sp_crear_venta(11, 2, NULL);
\echo '--- P2 empleado inactivo (se espera ERROR)'
CALL sp_crear_venta(1, 9, NULL);
\echo '--- P2 cliente inexistente (se espera ERROR)'
CALL sp_crear_venta(999, 2, NULL);

\echo '--- P3 sp_agregar_producto_venta: laptop x1 y mouse x2 en la venta 11'
CALL sp_agregar_producto_venta(11, 1, 1);
CALL sp_agregar_producto_venta(11, 5, 2);
SELECT id_venta, total, descuento, estado FROM ventas WHERE id_venta = 11;
SELECT * FROM detalle_venta WHERE id_venta = 11 ORDER BY id_detalle;
\echo '--- P3 venta inexistente (se espera ERROR)'
CALL sp_agregar_producto_venta(999, 1, 1);

\echo '--- P4 sp_completar_venta: total 5040 -> descuento 10% = 504'
CALL sp_completar_venta(11);
SELECT id_venta, total, descuento, estado FROM ventas WHERE id_venta = 11;
\echo '--- P4 completar de nuevo (se espera ERROR)'
CALL sp_completar_venta(11);

\echo '--- P5 preparacion: venta 12 (cliente 3) con 2 monitores'
CALL sp_crear_venta(3, 2, NULL);
CALL sp_agregar_producto_venta(12, 7, 2);
SELECT id_producto, nombre, stock FROM productos WHERE id_producto = 7;

\echo '--- P5 el vendedor NO puede anular (se espera ERROR de permiso)'
CALL sp_anular_venta(12);

\c tienda_tecnologia u_gerente
\echo '--- P5 sp_anular_venta como gerente: el stock del monitor vuelve a 12'
CALL sp_anular_venta(12);
SELECT id_venta, estado FROM ventas WHERE id_venta = 12;
SELECT id_producto, nombre, stock FROM productos WHERE id_producto = 7;
\echo '--- P5 anular de nuevo (se espera ERROR)'
CALL sp_anular_venta(12);

\echo
\echo '################################################################'
\echo '# 8.3 DISPARADORES'
\echo '################################################################'
\c tienda_tecnologia postgres

\echo '--- T1 + T2 (detalle_venta): estado inicial de la venta 9 y del router (producto 9)'
SELECT id_venta, total, estado FROM ventas WHERE id_venta = 9;
SELECT id_producto, nombre, precio, stock FROM productos WHERE id_producto = 9;

\echo '--- T1 INSERT sin precio: el trigger toma el precio vigente (420) y descuenta stock 20 -> 18'
\echo '--- T2 el total de la venta 9 pasa de 5200 a 6040'
INSERT INTO detalle_venta (id_venta, id_producto, cantidad) VALUES (9, 9, 2);
SELECT id_producto, cantidad, precio_unitario, subtotal FROM detalle_venta WHERE id_venta = 9 AND id_producto = 9;
SELECT id_venta, total FROM ventas WHERE id_venta = 9;
SELECT id_producto, stock FROM productos WHERE id_producto = 9;

\echo '--- T1 UPDATE de cantidad 2 -> 3: stock 18 -> 17, total 6040 -> 6460'
UPDATE detalle_venta SET cantidad = 3 WHERE id_venta = 9 AND id_producto = 9;
SELECT id_venta, total FROM ventas WHERE id_venta = 9;
SELECT id_producto, stock FROM productos WHERE id_producto = 9;

\echo '--- T1 stock insuficiente: 500 laptops (se espera ERROR)'
INSERT INTO detalle_venta (id_venta, id_producto, cantidad) VALUES (9, 1, 500);
\echo '--- T1 agregar producto a una venta COMPLETADA (se espera ERROR)'
INSERT INTO detalle_venta (id_venta, id_producto, cantidad) VALUES (1, 9, 1);

\echo '--- T1 DELETE del detalle: el stock vuelve a 20 y T2 deja el total en 5200'
DELETE FROM detalle_venta WHERE id_venta = 9 AND id_producto = 9;
SELECT id_venta, total FROM ventas WHERE id_venta = 9;
SELECT id_producto, stock FROM productos WHERE id_producto = 9;

\echo '--- T3 auditoria de precios (como u_gerente): mouse 120 -> 130'
\c tienda_tecnologia u_gerente
UPDATE productos SET precio = 130 WHERE id_producto = 5;
\echo '--- T3 mismo precio: NO genera auditoria (condicion WHEN)'
UPDATE productos SET precio = 130 WHERE id_producto = 5;
SELECT id_auditoria, tabla, operacion, usuario, descripcion
FROM auditoria WHERE tabla = 'productos' ORDER BY id_auditoria DESC LIMIT 2;

\c tienda_tecnologia postgres
\echo '--- T4 proteger salario: reducir 500 (se espera ERROR)'
UPDATE empleados SET salario = salario - 500 WHERE id_empleado = 2;
\echo '--- T4 aumentar 200 (permitido)'
UPDATE empleados SET salario = salario + 200 WHERE id_empleado = 2;
SELECT id_empleado, nombre, salario FROM empleados WHERE id_empleado = 2;

\echo '--- T5 puntos de fidelidad: cliente 10, venta 10 (total 6500) pendiente'
SELECT id_cliente, saldo_puntos FROM clientes WHERE id_cliente = 10;
\echo '--- T5 UPDATE directo a COMPLETADA: +650 puntos'
UPDATE ventas SET estado = 'COMPLETADA' WHERE id_venta = 10;
SELECT id_cliente, saldo_puntos FROM clientes WHERE id_cliente = 10;
\echo '--- T5 anular con el procedimiento: se restan los 650 puntos y vuelve el stock'
CALL sp_anular_venta(10);
SELECT id_cliente, saldo_puntos FROM clientes WHERE id_cliente = 10;
SELECT id_producto, nombre, stock FROM productos WHERE id_producto IN (3, 11) ORDER BY id_producto;
SELECT id_auditoria, tabla, usuario, descripcion
FROM auditoria WHERE tabla = 'ventas' ORDER BY id_auditoria DESC LIMIT 5;

\echo
\echo '################################################################'
\echo '# 8.4 ROLES, USUARIOS Y PERMISOS'
\echo '################################################################'

\echo '--- Roles creados'
SELECT rolname AS rol, rolcanlogin AS puede_login
FROM pg_roles WHERE rolname LIKE 'rol\_%' ORDER BY rolname;

\echo '--- Usuarios y el rol asignado'
SELECT u.rolname AS usuario, r.rolname AS rol, u.rolcanlogin AS puede_login
FROM pg_roles u
JOIN pg_auth_members m ON m.member = u.oid
JOIN pg_roles r        ON r.oid = m.roleid
WHERE u.rolname LIKE 'u\_%'
ORDER BY u.rolname;

\echo '--- Matriz de privilegios sobre tablas (nivel tabla)'
SELECT grantee AS rol, table_name AS tabla,
       string_agg(privilege_type, ', ' ORDER BY privilege_type) AS privilegios
FROM information_schema.table_privileges
WHERE grantee LIKE 'rol\_%' AND table_schema = 'public'
GROUP BY grantee, table_name
ORDER BY grantee, table_name;

\echo '--- Privilegios a nivel de columna (empleados para vendedor/auditor; productos para almacen)'
SELECT grantee AS rol, table_name AS tabla, privilege_type AS privilegio,
       string_agg(column_name, ', ' ORDER BY column_name) AS columnas
FROM information_schema.column_privileges
WHERE table_schema = 'public'
  AND ((table_name = 'empleados' AND grantee IN ('rol_vendedor', 'rol_auditor') AND privilege_type = 'SELECT')
    OR (table_name = 'productos' AND grantee = 'rol_almacen' AND privilege_type = 'UPDATE'))
GROUP BY grantee, table_name, privilege_type
ORDER BY grantee;

\echo
\echo '=== Pruebas con u_admin (CONFIGURACION 1) ==='
\c tienda_tecnologia u_admin
SELECT current_user AS usuario_conectado;
CREATE TABLE prueba_admin (id INTEGER, nota TEXT);
INSERT INTO prueba_admin VALUES (1, 'el admin puede crear y escribir');
SELECT * FROM prueba_admin;
DROP TABLE prueba_admin;
\echo '(OK: CREATE, INSERT, SELECT y DROP permitidos)'

\echo
\echo '=== Pruebas con u_gerente (CONFIGURACION 2) ==='
\c tienda_tecnologia u_gerente
\echo '--- Puede ver salarios'
SELECT nombre, apellido, salario FROM empleados ORDER BY id_empleado LIMIT 3;
\echo '--- Puede insertar y borrar categorias'
INSERT INTO categorias (nombre, descripcion) VALUES ('Camaras', 'Camaras de seguridad');
DELETE FROM categorias WHERE nombre = 'Camaras';
\echo '--- NO puede borrar productos: REVOKE DELETE (se espera ERROR)'
DELETE FROM productos WHERE id_producto = 12;

\echo
\echo '=== Pruebas con u_vendedor (CONFIGURACION 3) ==='
\c tienda_tecnologia u_vendedor
\echo '--- Puede consultar productos'
SELECT id_producto, nombre, precio FROM productos ORDER BY id_producto LIMIT 3;
\echo '--- Puede ver columnas permitidas de empleados'
SELECT id_empleado, nombre, cargo FROM empleados ORDER BY id_empleado LIMIT 3;
\echo '--- NO puede ver salario (se espera ERROR)'
SELECT salario FROM empleados;
\echo '--- NO puede cambiar precios (se espera ERROR)'
UPDATE productos SET precio = 1 WHERE id_producto = 1;
\echo '--- NO puede borrar clientes (se espera ERROR)'
DELETE FROM clientes WHERE id_cliente = 11;
\echo '--- NO puede modificar ventas directamente (se espera ERROR)'
UPDATE ventas SET estado = 'ANULADA' WHERE id_venta = 9;
\echo '--- NO puede ejecutar sp_anular_venta (se espera ERROR)'
CALL sp_anular_venta(9);

\echo
\echo '=== Pruebas con u_almacen (CONFIGURACION 4) ==='
\c tienda_tecnologia u_almacen
\echo '--- Puede ver productos y el reporte de bajo stock'
SELECT id_producto, nombre, stock FROM productos WHERE id_producto = 4;
SELECT * FROM fn_productos_bajo_stock();
\echo '--- Puede reponer stock del iPhone (6 -> 16)'
UPDATE productos SET stock = stock + 10 WHERE id_producto = 4;
SELECT id_producto, nombre, stock FROM productos WHERE id_producto = 4;
\echo '--- NO puede cambiar precios (se espera ERROR)'
UPDATE productos SET precio = 1 WHERE id_producto = 4;
\echo '--- NO puede ver clientes (REVOKE SELECT, se espera ERROR)'
SELECT * FROM clientes;
\echo '--- NO puede ver ventas (se espera ERROR)'
SELECT * FROM ventas;

\echo
\echo '=== Pruebas con u_auditor (CONFIGURACION 5) ==='
\c tienda_tecnologia u_auditor
\echo '--- Puede leer la auditoria'
SELECT COUNT(*) AS registros_auditoria FROM auditoria;
\echo '--- Puede ver empleados salvo el salario'
SELECT nombre, cargo, fecha_ingreso FROM empleados ORDER BY id_empleado LIMIT 3;
\echo '--- NO puede ver salario (se espera ERROR)'
SELECT nombre, salario FROM empleados;
\echo '--- NO puede insertar (solo lectura, se espera ERROR)'
INSERT INTO categorias (nombre) VALUES ('Intento');
\echo '--- NO puede borrar (se espera ERROR)'
DELETE FROM auditoria;

\echo
\echo '################################################################'
\echo '# 8.5 RESTRICCIONES DE INTEGRIDAD (como postgres)'
\echo '################################################################'
\c tienda_tecnologia postgres

\echo '--- CHECK: precio negativo (se espera ERROR)'
INSERT INTO productos (nombre, id_categoria, id_proveedor, precio, stock) VALUES ('Prueba precio', 1, 1, -50, 1);
\echo '--- CHECK: estado de venta invalido (se espera ERROR)'
INSERT INTO ventas (id_cliente, id_empleado, estado) VALUES (1, 2, 'INEXISTENTE');
\echo '--- CHECK: stock negativo (se espera ERROR)'
UPDATE productos SET stock = -1 WHERE id_producto = 1;
\echo '--- UNIQUE: CI duplicada (se espera ERROR)'
INSERT INTO clientes (nombre, apellido, ci, email) VALUES ('X', 'Y', '7845123', 'x@mail.com');
\echo '--- NOT NULL: cliente sin nombre (se espera ERROR)'
INSERT INTO clientes (apellido, ci, email) VALUES ('Sinnombre', '1234567', 'sn@mail.com');
\echo '--- FOREIGN KEY: categoria inexistente (se espera ERROR)'
INSERT INTO productos (nombre, id_categoria, id_proveedor, precio, stock) VALUES ('Prueba FK', 999, 1, 100, 1);
\echo '--- FOREIGN KEY ON DELETE RESTRICT: borrar categoria con productos (se espera ERROR)'
DELETE FROM categorias WHERE id_categoria = 1;

\echo
\echo '################################################################'
\echo '# 8.6 RESUMEN FINAL: registros por tabla'
\echo '################################################################'
SELECT 'categorias' AS tabla, COUNT(*) AS registros FROM categorias
UNION ALL SELECT 'proveedores',   COUNT(*) FROM proveedores
UNION ALL SELECT 'productos',     COUNT(*) FROM productos
UNION ALL SELECT 'clientes',      COUNT(*) FROM clientes
UNION ALL SELECT 'empleados',     COUNT(*) FROM empleados
UNION ALL SELECT 'ventas',        COUNT(*) FROM ventas
UNION ALL SELECT 'detalle_venta', COUNT(*) FROM detalle_venta
UNION ALL SELECT 'auditoria',     COUNT(*) FROM auditoria
ORDER BY tabla;
