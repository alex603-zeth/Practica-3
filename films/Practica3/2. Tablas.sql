-- ============================================================================
-- ESTRUCTURA DE TABLAS
-- ============================================================================

CREATE TABLE categorias (
    id_categoria  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre        VARCHAR(50)  NOT NULL UNIQUE,
    descripcion   VARCHAR(200)
);

CREATE TABLE proveedores (
    id_proveedor  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre        VARCHAR(100) NOT NULL,
    telefono      VARCHAR(20),
    email         VARCHAR(100) UNIQUE,
    ciudad        VARCHAR(50)  NOT NULL
);

CREATE TABLE productos (
    id_producto   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre        VARCHAR(100) NOT NULL,
    id_categoria  INTEGER NOT NULL,
    id_proveedor  INTEGER NOT NULL,
    precio        NUMERIC(10,2) NOT NULL,
    stock         INTEGER NOT NULL DEFAULT 0,
    stock_minimo  INTEGER NOT NULL DEFAULT 5,
    activo        BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_producto_nombre UNIQUE (nombre),
    CONSTRAINT chk_producto_precio CHECK (precio > 0),
    CONSTRAINT chk_producto_stock CHECK (stock >= 0),
    CONSTRAINT chk_producto_stock_min CHECK (stock_minimo >= 0),
    CONSTRAINT fk_producto_categoria FOREIGN KEY (id_categoria)
        REFERENCES categorias (id_categoria) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_producto_proveedor FOREIGN KEY (id_proveedor)
        REFERENCES proveedores (id_proveedor) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE clientes (
    id_cliente      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre          VARCHAR(50) NOT NULL,
    apellido        VARCHAR(50) NOT NULL,
    ci              VARCHAR(15) NOT NULL UNIQUE,
    email           VARCHAR(100) UNIQUE,
    telefono        VARCHAR(15),
    fecha_registro  DATE NOT NULL DEFAULT CURRENT_DATE,
    saldo_puntos    INTEGER NOT NULL DEFAULT 0,
    CONSTRAINT chk_cliente_email CHECK (email LIKE '%@%'),
    CONSTRAINT chk_cliente_puntos CHECK (saldo_puntos >= 0)
);

CREATE TABLE empleados (
    id_empleado    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre         VARCHAR(50) NOT NULL,
    apellido       VARCHAR(50) NOT NULL,
    cargo          VARCHAR(50) NOT NULL,
    salario        NUMERIC(10,2) NOT NULL,
    fecha_ingreso  DATE NOT NULL,
    email          VARCHAR(100) UNIQUE,
    activo         BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_empleado_salario CHECK (salario > 0),
    CONSTRAINT chk_empleado_ingreso CHECK (fecha_ingreso >= DATE '2000-01-01')
);

CREATE TABLE ventas (
    id_venta     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_cliente   INTEGER NOT NULL,
    id_empleado  INTEGER NOT NULL,
    fecha        TIMESTAMP NOT NULL DEFAULT NOW(),
    total        NUMERIC(12,2) NOT NULL DEFAULT 0,
    descuento    NUMERIC(12,2) NOT NULL DEFAULT 0,
    estado       VARCHAR(12) NOT NULL DEFAULT 'PENDIENTE',
    CONSTRAINT chk_venta_total CHECK (total >= 0),
    CONSTRAINT chk_venta_descuento CHECK (descuento >= 0),
    CONSTRAINT chk_venta_estado CHECK (estado IN ('PENDIENTE', 'COMPLETADA', 'ANULADA')),
    CONSTRAINT fk_venta_cliente FOREIGN KEY (id_cliente)
        REFERENCES clientes (id_cliente) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_venta_empleado FOREIGN KEY (id_empleado)
        REFERENCES empleados (id_empleado) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE detalle_venta (
    id_detalle       INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_venta         INTEGER NOT NULL,
    id_producto      INTEGER NOT NULL,
    cantidad         INTEGER NOT NULL,
    precio_unitario  NUMERIC(10,2) NOT NULL,
    subtotal         NUMERIC(12,2) GENERATED ALWAYS AS (cantidad * precio_unitario) STORED,
    CONSTRAINT chk_detalle_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_detalle_precio CHECK (precio_unitario > 0),
    CONSTRAINT uq_detalle_venta_producto UNIQUE (id_venta, id_producto),
    CONSTRAINT fk_detalle_venta FOREIGN KEY (id_venta)
        REFERENCES ventas (id_venta) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detalle_producto FOREIGN KEY (id_producto)
        REFERENCES productos (id_producto) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE auditoria (
    id_auditoria  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tabla         VARCHAR(50)  NOT NULL,
    operacion     VARCHAR(10)  NOT NULL,
    usuario       VARCHAR(50)  NOT NULL DEFAULT SESSION_USER,
    fecha         TIMESTAMP    NOT NULL DEFAULT NOW(),
    descripcion   TEXT         NOT NULL,
    CONSTRAINT chk_auditoria_operacion CHECK (operacion IN ('INSERT', 'UPDATE', 'DELETE'))
);