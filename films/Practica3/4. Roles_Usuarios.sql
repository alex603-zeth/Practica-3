-- ============================================================================
-- ROLES Y USUARIOS 
-- ============================================================================
CREATE ROLE rol_admin    NOLOGIN;   -- administracion total
CREATE ROLE rol_gerente  NOLOGIN;   -- gestion del catalogo, supervision y anulaciones
CREATE ROLE rol_vendedor NOLOGIN;   -- atencion de ventas y clientes
CREATE ROLE rol_almacen  NOLOGIN;   -- control de inventario y proveedores
CREATE ROLE rol_auditor  NOLOGIN;   -- consulta y fiscalizacion (solo lectura)

CREATE USER u_admin    PASSWORD 'Admin#2026'    IN ROLE rol_admin;
CREATE USER u_gerente  PASSWORD 'Gerente#2026'  IN ROLE rol_gerente;
CREATE USER u_vendedor PASSWORD 'Vendedor#2026' IN ROLE rol_vendedor;
CREATE USER u_almacen  PASSWORD 'Almacen#2026'  IN ROLE rol_almacen;
CREATE USER u_auditor  PASSWORD 'Auditor#2026'  IN ROLE rol_auditor;