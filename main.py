import sys
from pathlib import Path
sys.path.append(str(Path(__file__).parent))

def generar():
    from database.generar_datos import crear_base_datos, exportar_csv
    print("Generando base de datos de ventas para Power BI...")
    crear_base_datos()
    exportar_csv()

def exportar_excel():
    import sqlite3
    import pandas as pd
    from datetime import datetime

    conn = sqlite3.connect(str(Path(__file__).parent / "data" / "ventas.db"))
    dir_salida = Path(__file__).parent / "data"
    timestamp = datetime.now().strftime("%Y%m%d")

    with pd.ExcelWriter(dir_salida / f"datos_ventas_{timestamp}.xlsx", engine="openpyxl") as writer:
        vistas = [
            "v_kpis_generales", "v_ventas_por_dia", "v_top_productos",
            "v_ventas_por_categoria", "v_ventas_por_segmento",
            "v_ranking_vendedores", "v_evolucion_mensual"
        ]
        for vista in vistas:
            df = pd.read_sql(f"SELECT * FROM {vista}", conn)
            nombre_hoja = vista.replace("v_", "")[:31]
            df.to_excel(writer, sheet_name=nombre_hoja, index=False)
            print(f"Hoja '{nombre_hoja}': {len(df)} registros")
    conn.close()

if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--export-excel", action="store_true", help="Exportar vistas a Excel")
    args = parser.parse_args()

    if args.export_excel:
        exportar_excel()
    else:
        generar()
