CREATE TABLE IF NOT EXISTS dim_cliente (
    id_cliente INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre TEXT NOT NULL,
    apellido TEXT NOT NULL,
    email TEXT,
    telefono TEXT,
    pais TEXT NOT NULL,
    ciudad TEXT NOT NULL,
    direccion TEXT,
    fecha_registro DATE NOT NULL,
    segmento TEXT CHECK(segmento IN ('Premium', 'Standard', 'Economico')),
    fecha_alta DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS dim_producto (
    id_producto INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo_sku TEXT UNIQUE NOT NULL,
    nombre_producto TEXT NOT NULL,
    categoria TEXT NOT NULL,
    subcategoria TEXT,
    marca TEXT,
    precio_unitario REAL NOT NULL,
    costo_unitario REAL NOT NULL,
    proveedor TEXT,
    stock_actual INTEGER DEFAULT 0,
    fecha_alta DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS dim_vendedor (
    id_vendedor INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre TEXT NOT NULL,
    apellido TEXT NOT NULL,
    email TEXT,
    region TEXT NOT NULL,
    sucursal TEXT NOT NULL,
    fecha_contratacion DATE NOT NULL,
    cargo TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_tiempo (
    id_fecha INTEGER PRIMARY KEY,
    fecha DATE NOT NULL,
    dia INTEGER NOT NULL,
    mes INTEGER NOT NULL,
    nombre_mes TEXT NOT NULL,
    trimestre INTEGER NOT NULL,
    anio INTEGER NOT NULL,
    dia_semana INTEGER NOT NULL,
    nombre_dia TEXT NOT NULL,
    es_fin_semana INTEGER DEFAULT 0,
    es_feriado INTEGER DEFAULT 0,
    semana_anio INTEGER
);

CREATE TABLE IF NOT EXISTS fact_ventas (
    id_venta INTEGER PRIMARY KEY AUTOINCREMENT,
    id_cliente INTEGER NOT NULL,
    id_producto INTEGER NOT NULL,
    id_vendedor INTEGER NOT NULL,
    id_fecha INTEGER NOT NULL,
    cantidad INTEGER NOT NULL CHECK(cantidad > 0),
    precio_unitario REAL NOT NULL,
    descuento REAL DEFAULT 0,
    importe_bruto REAL DEFAULT 0,
    importe_neto REAL DEFAULT 0,
    costo_total REAL DEFAULT 0,
    metodo_pago TEXT CHECK(metodo_pago IN ('Efectivo', 'Tarjeta', 'Transferencia', 'Cripto')),
    fecha_transaccion DATETIME NOT NULL,
    FOREIGN KEY (id_cliente) REFERENCES dim_cliente(id_cliente),
    FOREIGN KEY (id_producto) REFERENCES dim_producto(id_producto),
    FOREIGN KEY (id_vendedor) REFERENCES dim_vendedor(id_vendedor),
    FOREIGN KEY (id_fecha) REFERENCES dim_tiempo(id_fecha)
);

CREATE INDEX IF NOT EXISTS idx_ventas_fecha ON fact_ventas(id_fecha);
CREATE INDEX IF NOT EXISTS idx_ventas_cliente ON fact_ventas(id_cliente);
CREATE INDEX IF NOT EXISTS idx_ventas_producto ON fact_ventas(id_producto);
CREATE INDEX IF NOT EXISTS idx_ventas_vendedor ON fact_ventas(id_vendedor);
