-- ============================================================================
-- INSERCION DE DATOS 
-- ============================================================================

INSERT INTO categorias (nombre, descripcion) VALUES
 ('Laptops',        'Computadoras portatiles'),
 ('Celulares',      'Telefonos inteligentes'),
 ('Accesorios',     'Mouse, teclados y perifericos'),
 ('Monitores',      'Pantallas y monitores'),
 ('Impresoras',     'Impresoras y multifuncionales'),
 ('Redes',          'Routers, switches y access points'),
 ('Almacenamiento', 'Discos duros, SSD y memorias'),
 ('Audio',          'Audifonos y parlantes'),
 ('Gaming',         'Accesorios para videojuegos'),
 ('Software',       'Licencias y programas');

INSERT INTO proveedores (nombre, telefono, email, ciudad) VALUES
 ('TecnoAndes SRL',       '2-2201001', 'ventas@tecnoandes.bo',    'La Paz'),
 ('Importadora Global',   '3-3302002', 'contacto@impglobal.bo',   'Santa Cruz'),
 ('CompuMundo',           '4-4403003', 'info@compumundo.bo',      'Cochabamba'),
 ('Distribuidora Sucre',  '4-6404004', 'pedidos@distsucre.bo',    'Sucre'),
 ('ElectroPotosi',        '2-6225005', 'ventas@electropotosi.bo', 'Potosi'),
 ('DigitalBol',           '2-2206006', 'info@digitalbol.bo',      'La Paz'),
 ('Redes del Sur',        '4-6647007', 'comercial@redessur.bo',   'Tarija'),
 ('AudioMax',             '3-3308008', 'audio@audiomax.bo',       'Santa Cruz'),
 ('GamerZone Bolivia',    '4-4409009', 'gz@gamerzone.bo',         'Cochabamba'),
 ('SoftLicencias',        '2-2210010', 'licencias@softlic.bo',    'La Paz');

INSERT INTO productos (nombre, id_categoria, id_proveedor, precio, stock, stock_minimo) VALUES
 ('Laptop Lenovo IdeaPad 15',        1, 1, 4800.00,  15,  5),
 ('Laptop HP Pavilion 14',           1, 3, 5600.00,   8, 10),
 ('Samsung Galaxy A54',              2, 2, 2900.00,  25,  5),
 ('iPhone 13 128GB',                 2, 2, 5200.00,   6,  8),
 ('Mouse inalambrico Logitech',      3, 6,  120.00,  60, 10),
 ('Teclado mecanico Redragon',       9, 9,  280.00,  30,  5),
 ('Monitor LG 24 pulgadas Full HD',  4, 1, 1250.00,  12,  5),
 ('Impresora Epson L3250',           5, 3, 1650.00,  10,  3),
 ('Router TP-Link AX1500',           6, 7,  420.00,  20,  5),
 ('Disco SSD Kingston 1TB',          7, 6,  480.00,  40, 10),
 ('Audifonos Sony WH-CH520',         8, 8,  350.00,  22,  5),
 ('Licencia Office 365 anual',      10, 10, 390.00, 100, 20);

INSERT INTO clientes (nombre, apellido, ci, email, telefono, fecha_registro, saldo_puntos) VALUES
 ('Juan',    'Mamani',    '7845123', 'juan.mamani@mail.com',    '71234567', '2025-01-15', 453),
 ('Maria',   'Condori',   '6123987', 'maria.condori@mail.com',  '72345678', '2025-02-20', 308),
 ('Carlos',  'Flores',    '5987456', 'carlos.flores@mail.com',  '73456789', '2025-03-05', 237),
 ('Lucia',   'Choque',    '8123654', 'lucia.choque@mail.com',   '74567890', '2025-04-18', 138),
 ('Pedro',   'Gutierrez', '4456789', 'pedro.gutierrez@mail.com','75678901', '2025-05-22', 117),
 ('Ana',     'Vargas',    '9012345', 'ana.vargas@mail.com',     '76789012', '2025-06-30',  40),
 ('Luis',    'Rojas',     '3345678', 'luis.rojas@mail.com',     '77890123', '2025-08-09',   0),
 ('Sofia',   'Mendoza',   '6678901', 'sofia.mendoza@mail.com',  '78901234', '2025-09-14', 547),
 ('Diego',   'Torrez',    '7789012', 'diego.torrez@mail.com',   '79012345', '2025-10-27',   0),
 ('Valeria', 'Quispe',    '8890123', 'valeria.quispe@mail.com', '70123456', '2025-11-11',   0);

INSERT INTO empleados (nombre, apellido, cargo, salario, fecha_ingreso, email, activo) VALUES
 ('Roberto',   'Salazar',  'Gerente General', 9500.00, '2018-03-01', 'roberto.salazar@tiendatec.bo',  TRUE),
 ('Carla',     'Medina',   'Vendedor',        4200.00, '2020-06-15', 'carla.medina@tiendatec.bo',     TRUE),
 ('Jorge',     'Ramirez',  'Vendedor',        4200.00, '2021-02-10', 'jorge.ramirez@tiendatec.bo',    TRUE),
 ('Elena',     'Prado',    'Vendedor',        4000.00, '2022-08-01', 'elena.prado@tiendatec.bo',      TRUE),
 ('Marcos',    'Aguilar',  'Vendedor',        3900.00, '2023-05-20', 'marcos.aguilar@tiendatec.bo',   TRUE),
 ('Silvia',    'Paredes',  'Almacenista',     3800.00, '2019-11-11', 'silvia.paredes@tiendatec.bo',   TRUE),
 ('Hugo',      'Villca',   'Almacenista',     3600.00, '2024-01-08', 'hugo.villca@tiendatec.bo',      TRUE),
 ('Patricia',  'Lazo',     'Contadora',       5200.00, '2019-04-22', 'patricia.lazo@tiendatec.bo',    TRUE),
 ('Fernando',  'Ortiz',    'Cajero',          3500.00, '2024-09-02', 'fernando.ortiz@tiendatec.bo',   FALSE),
 ('Daniela',   'Cruz',     'Soporte Tecnico', 4500.00, '2022-02-14', 'daniela.cruz@tiendatec.bo',     TRUE);

INSERT INTO ventas (id_cliente, id_empleado, fecha, descuento, estado) VALUES
 (1,  2, '2026-11-03 10:15', 504.00, 'COMPLETADA'),
 (2,  3, '2026-11-05 11:40', 162.50, 'COMPLETADA'),
 (3,  2, '2026-11-08 15:05', 125.00, 'COMPLETADA'),
 (4,  4, '2026-11-12 09:30',   0.00, 'COMPLETADA'),
 (5,  5, '2026-11-15 16:20',   0.00, 'COMPLETADA'),
 (6,  3, '2026-11-20 12:10',   0.00, 'COMPLETADA'),
 (7,  4, '2026-11-25 17:45',   0.00, 'ANULADA'),
 (8,  2, '2026-12-01 10:00', 608.00, 'COMPLETADA'),
 (9,  5, '2026-12-05 14:25',   0.00, 'PENDIENTE'),
 (10, 3, '2026-12-08 18:00',   0.00, 'PENDIENTE');

INSERT INTO detalle_venta (id_venta, id_producto, cantidad, precio_unitario) VALUES
 (1,  1, 1, 4800.00),
 (1,  5, 2,  120.00),
 (2,  3, 1, 2900.00),
 (2, 11, 1,  350.00),
 (3,  7, 2, 1250.00),
 (4, 10, 2,  480.00),
 (4,  9, 1,  420.00),
 (5, 12, 3,  390.00),
 (6,  6, 1,  280.00),
 (6,  5, 1,  120.00),
 (7,  8, 1, 1650.00),
 (8,  2, 1, 5600.00),
 (8, 10, 1,  480.00),
 (9,  4, 1, 5200.00),
 (10, 3, 2, 2900.00),
 (10,11, 2,  350.00);

-- El total de cada venta es la suma de sus detalles
UPDATE ventas v
   SET total = COALESCE((SELECT SUM(d.subtotal) FROM detalle_venta d WHERE d.id_venta = v.id_venta), 0);

INSERT INTO auditoria (tabla, operacion, usuario, fecha, descripcion) VALUES
 ('productos', 'UPDATE', 'u_gerente',  '2026-11-01 09:00', 'Producto 5 (Mouse inalambrico Logitech): precio 110.00 -> 120.00'),
 ('productos', 'UPDATE', 'u_gerente',  '2026-11-01 09:05', 'Producto 10 (Disco SSD Kingston 1TB): precio 450.00 -> 480.00'),
 ('clientes',  'INSERT', 'u_vendedor', '2026-11-02 10:30', 'Cliente 10 registrado (Valeria Quispe)'),
 ('ventas',    'UPDATE', 'u_vendedor', '2026-11-03 10:20', 'Venta 1: estado PENDIENTE -> COMPLETADA'),
 ('ventas',    'UPDATE', 'u_vendedor', '2026-11-05 11:45', 'Venta 2: estado PENDIENTE -> COMPLETADA'),
 ('productos', 'UPDATE', 'u_gerente',  '2026-11-10 08:50', 'Producto 9 (Router TP-Link AX1500): precio 400.00 -> 420.00'),
 ('ventas',    'UPDATE', 'u_gerente',  '2026-11-26 09:15', 'Venta 7: estado PENDIENTE -> ANULADA'),
 ('empleados', 'UPDATE', 'postgres',   '2026-11-28 08:00', 'Empleado 2 (Carla Medina): salario 4000.00 -> 4200.00'),
 ('productos', 'UPDATE', 'u_gerente',  '2026-11-30 17:10', 'Producto 7 (Monitor LG 24 pulgadas Full HD): precio 1200.00 -> 1250.00'),
 ('ventas',    'UPDATE', 'u_vendedor', '2026-12-01 10:05', 'Venta 8: estado PENDIENTE -> COMPLETADA');