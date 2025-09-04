# ETLReport-cobol-DB2

El proyecto ETLReport-cobol-DB2 tiene como finalidad implementar un flujo ETL
en COBOL con SQL embebido sobre DB2, partiendo de un fichero secuencial de 
contrataciones, validando la información y generando un informe en un nuevo 
fichero secuencial.

Entrada: Fichero secuencial con registros de contrataciones.
Transformación: Validación de campos (fechas,reglas de negocio).
Carga: Grabación de datos en una tabla de DB2.
Salida: Fichero secuencial de informe generado desde la tabla de DB2.

PROGRA01
Lee el fichero secuencial de entrada.
Aplica validaciones: Fechas válidas (formato AAAA-MM-DD).
Utiliza SQL embebido para insertar en la tabla de DB2.
Maneja errores con ROLLBACK en caso de inconsistencia.

PROGRA02
Accede a la tabla de DB2.
Utiliza cursores para recorrer los registros.
Aplica las transformaciones necesarias para generar el reporte.
Escribe un fichero secuencial de salida como informe consolidado.

Componentes Técnicos

Lenguaje: COBOL.
Base de Datos: DB2 (SQL embebido).
Entorno: Mainframe (z/OS).
Gestión de ficheros: Sequential.
Control de transacciones: COMMIT y ROLLBACK.

Flujo del Proceso.

Fichero Entrada (Contrataciones) → PROGRA01 → Tabla DB2
Tabla DB2 → PROGRA02 → Fichero Informe de Salida

Consideraciones

Las validaciones deben asegurar la calidad de datos antes de la carga en DB2.
Las operaciones de inserción deben estar protegidas con control de 
transacciones (COMMIT/ROLLBACK).
El informe debe ser legible, con formato fijo, listo 
para su explotación o impresión.


