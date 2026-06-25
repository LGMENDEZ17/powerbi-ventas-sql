import sqlite3
import pandas as pd
import numpy as np
from pathlib import Path
from datetime import datetime, timedelta
import random

random.seed(42)
np.random.seed(42)

DIR_PROYECTO = Path(__file__).parent.parent
RUTA_DB = DIR_PROYECTO / "data" / "ventas.db"

def generar_dim_tiempo(anio_inicio=2020, anio_fin=2025):
    registros = []
    inicio = datetime(anio_inicio, 1, 1)
    fin = datetime(anio_fin, 12, 31)
    dias = (fin - inicio).days + 1

    for i in range(dias):
        fecha = inicio + timedelta(days=i)
        id_fecha = int(fecha.strftime("%Y%m%d"))
        registros.append({
            "id_fecha": id_fecha,
            "fecha": fecha.strftime("%Y-%m-%d"),
            "dia": fecha.day,
            "mes": fecha.month,
            "nombre_mes": fecha.strftime("%B"),
            "trimestre": (fecha.month - 1) // 3 + 1,
            "anio": fecha.year,
            "dia_semana": fecha.isoweekday(),
            "nombre_dia": fecha.strftime("%A"),
            "es_fin_semana": 1 if fecha.weekday() >= 5 else 0,
            "semana_anio": fecha.isocalendar()[1],
        })
    return pd.DataFrame(registros)

def generar_clientes(n=500):
    nombres = ["Juan", "María", "Carlos", "Ana", "Pedro", "Laura", "Diego", "Sofía", "José", "Valentina"]
    apellidos = ["García", "Rodríguez", "Martínez", "López", "Hernández", "Pérez", "González", "Díaz", "Torres", "Ramírez"]
    paises = ["Argentina", "México", "Colombia", "Chile", "Perú", "Brasil", "Uruguay", "Costa Rica"]
    ciudades = ["Buenos Aires", "CDMX", "Bogotá", "Santiago", "Lima", "São Paulo", "Montevideo", "San José"]
    segmentos = ["Premium", "Standard", "Economico"]

    clientes = []
    for i in range(n):
        pais_idx = random.randint(0, len(paises) - 1)
        dias_atras = random.randint(365, 1825)
        clientes.append({
            "nombre": random.choice(nombres),
            "apellido": random.choice(apellidos),
            "email": f"cliente{i+1}@email.com",
            "pais": paises[pais_idx],
            "ciudad": ciudades[pais_idx],
            "segmento": random.choices(segmentos, weights=[0.2, 0.5, 0.3])[0],
            "fecha_registro": (datetime.now() - timedelta(days=dias_atras)).strftime("%Y-%m-%d"),
        })
    return pd.DataFrame(clientes)

def generar_productos(n=100):
    categorias = {
        "Electrónica": ["Smartphones", "Laptops", "Tablets", "Accesorios"],
        "Hogar": ["Electrodomésticos", "Muebles", "Decoración"],
        "Deportes": ["Fitness", "Outdoor", "Ropa deportiva"],
        "Libros": ["Tecnología", "Negocios", "Ficción"],
    }
    marcas = ["TechPro", "HomeStyle", "SportMax", "BookWorld", "DigitalLife", "ComfortHome"]
    proveedores = ["Distribuidora ABC", "Importadora XYZ", "Mayorista SA", "Proveedor Global"]

    productos = []
    for i in range(n):
        cat = random.choice(list(categorias.keys()))
        subcat = random.choice(categorias[cat])
        precio = round(random.uniform(10, 5000), 2)
        costo = round(precio * random.uniform(0.3, 0.7), 2)
        productos.append({
            "codigo_sku": f"SKU-{i+1:05d}",
            "nombre_producto": f"Producto {cat[:3]} {i+1}",
            "categoria": cat,
            "subcategoria": subcat,
            "marca": random.choice(marcas),
            "precio_unitario": precio,
            "costo_unitario": costo,
            "proveedor": random.choice(proveedores),
            "stock_actual": random.randint(10, 500),
        })
    return pd.DataFrame(productos)

def generar_vendedores(n=30):
    nombres = ["Roberto", "Gabriela", "Fernando", "Patricia", "Andrés", "Camila", "Santiago", "Valeria"]
    apellidos = ["Mendoza", "Castro", "Vargas", "Ríos", "Ortiz", "Medina", "Flores", "Acosta"]
    regiones = ["Norte", "Sur", "Este", "Oeste", "Centro"]
    sucursales = [f"Sucursal {chr(65+i)}" for i in range(8)]
    cargos = ["Vendedor Jr", "Vendedor Sr", "Ejecutivo de Cuentas", "Líder Comercial"]

    vendedores = []
    for i in range(n):
        dias_atras = random.randint(365, 3650)
        vendedores.append({
            "nombre": random.choice(nombres),
            "apellido": random.choice(apellidos),
            "email": f"vendedor{i+1}@empresa.com",
            "region": random.choice(regiones),
            "sucursal": random.choice(sucursales),
            "fecha_contratacion": (datetime.now() - timedelta(days=dias_atras)).strftime("%Y-%m-%d"),
            "cargo": random.choice(cargos),
        })
    return pd.DataFrame(vendedores)

def generar_ventas(df_cli, df_prod, df_vend, df_tiempo, n=10000):
    ventas = []
    for _ in range(n):
        cliente = df_cli.sample(1).iloc[0]
        producto = df_prod.sample(1).iloc[0]
        vendedor = df_vend.sample(1).iloc[0]
        fecha = df_tiempo.sample(1).iloc[0]
        cantidad = np.random.poisson(2) + 1
        descuento = random.choices([0, 0.05, 0.1, 0.15, 0.2], weights=[0.6, 0.15, 0.1, 0.1, 0.05])[0]

        cant = min(cantidad, 20)
        precio = producto["precio_unitario"]
        desc = descuento
        costo = producto["costo_unitario"]
        ventas.append({
            "id_cliente": cliente.name + 1,
            "id_producto": producto.name + 1,
            "id_vendedor": vendedor.name + 1,
            "id_fecha": fecha["id_fecha"],
            "cantidad": cant,
            "precio_unitario": precio,
            "descuento": desc,
            "importe_bruto": round(cant * precio, 2),
            "importe_neto": round(cant * precio * (1 - desc), 2),
            "costo_total": round(cant * costo, 2),
            "metodo_pago": random.choice(["Efectivo", "Tarjeta", "Transferencia", "Cripto"]),
            "fecha_transaccion": datetime.strptime(fecha["fecha"], "%Y-%m-%d").strftime("%Y-%m-%d %H:%M:%S"),
        })
    df = pd.DataFrame(ventas)
    return df.sort_values("fecha_transaccion").reset_index(drop=True)

def crear_base_datos():
    RUTA_DB.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(str(RUTA_DB))

    with open(Path(__file__).parent.parent / "sql" / "01_schema.sql", "r", encoding="utf-8") as f:
        conn.executescript(f.read())

    print("Generando dimensiones...")
    df_tiempo = generar_dim_tiempo()
    df_tiempo.to_sql("dim_tiempo", conn, if_exists="append", index=False)

    df_clientes = generar_clientes(500)
    df_clientes.to_sql("dim_cliente", conn, if_exists="append", index=False)

    df_productos = generar_productos(150)
    df_productos.to_sql("dim_producto", conn, if_exists="append", index=False)

    df_vendedores = generar_vendedores(30)
    df_vendedores.to_sql("dim_vendedor", conn, if_exists="append", index=False)

    print("Generando ventas...")
    df_ventas = generar_ventas(df_clientes, df_productos, df_vendedores, df_tiempo, 15000)
    df_ventas.to_sql("fact_ventas", conn, if_exists="append", index=False)

    print("Creando vistas analíticas...")
    with open(Path(__file__).parent.parent / "sql" / "02_analytics.sql", "r", encoding="utf-8") as f:
        conn.executescript(f.read())

    conn.close()
    print(f"\nBase de datos creada: {RUTA_DB}")
    print(f"  - {len(df_tiempo)} días")
    print(f"  - {len(df_clientes)} clientes")
    print(f"  - {len(df_productos)} productos")
    print(f"  - {len(df_vendedores)} vendedores")
    print(f"  - {len(df_ventas)} ventas")

def exportar_csv():
    conn = sqlite3.connect(str(RUTA_DB))
    dir_data = Path(__file__).parent.parent / "data"
    for tabla in ["dim_cliente", "dim_producto", "dim_vendedor", "dim_tiempo", "fact_ventas"]:
        df = pd.read_sql(f"SELECT * FROM {tabla}", conn)
        df.to_csv(dir_data / f"{tabla}.csv", index=False, encoding="utf-8-sig")
        print(f"Exportado: {tabla}.csv ({len(df)} registros)")
    conn.close()

if __name__ == "__main__":
    crear_base_datos()
    exportar_csv()
    print("\nDatos listos para Power BI. Conectate a: data/ventas.db")
