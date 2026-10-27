import mysql.connector
import os
import json
from dotenv import load_dotenv
from datetime import date, timedelta

load_dotenv()

HOST = os.getenv("HOST", "127.0.0.1")
USER = os.getenv("USER", "root")
PASS = os.getenv("PASS", "")
BBDD = os.getenv("BBDD", "dbproyecto")

def conectar():
    try:
        db = mysql.connector.connect(host=HOST, user=USER, password=PASS, database=BBDD) 
        return db 
    except mysql.connector.Error as e:
        print("No puedo conectar a la base de datos:",e)

def get_clientes():
    """ Obtiene un listado de clientes"""
    
    conexion = None
    try:
        conexion = conectar()
        if not conexion:
            raise Exception("No se pudo establecer la conexión con la base de datos.")

        query = "SELECT id FROM clientes ORDER BY apellidos DESC"
        parametros = []
        cur = conexion.cursor(dictionary=True, buffered=True)
        cur.execute(query, parametros)
        clientes = cur.fetchall()
        cur.close()
        return clientes
    except Exception as e:
        print(f"Error al obtener el listado de clietes en MySQL: {e}")
        if conexion:
            conexion.close()
        raise e
    finally:
        if conexion and conexion.is_connected():
            conexion.close()


def comprobar_facturas_cola(asesoria = None):
    """ comprueba las facturas enviadas por los clientes que están pendientes en diamaweb"""
    conexion = conectar()
    
    if conexion is None:
        print("Error: No se pudo establecer la conexión.")
        return False
    
    parametros = []
    
    query = "SELECT * FROM despachos_facturas_ia WHERE estado = 'pendiente'"
    if asesoria is not None:
        query += " AND despacho = %s"
        parametros.append(asesoria)
    
    query += " ORDER BY id"
        
    try:
        cur = conexion.cursor(dictionary=True, buffered=True)
        cur.execute(query, parametros)
        resultado = cur.fetchall()
        return resultado 
    except Exception as e:
        print(f"Error al consultar la base de datos: {e}")
        return False
    finally:
        if cur:
            cur.close()
        if conexion:
            conexion.close()      

def comprobar_facturas_borradas(asesoria = None):
    """ comprueba las facturas borradas en diamaweb y borra las carpetas locales """
    conexion = conectar()
    
    if conexion is None:
        print("Error: No se pudo establecer la conexión.")
        return False
    
    hoy = date.today()
    query = "SELECT id, directorio_ia, directorio_dweb FROM despachos_facturas_ia WHERE deleted_at IS NOT NULL AND DATE(deleted_at) = %s "
    parametros = [hoy]
    
    if asesoria is not None:
        query += " AND despacho = %s"
        parametros.append(asesoria)
    
    query += " ORDER BY id"
        
    try:
        cur = conexion.cursor(dictionary=True, buffered=True)
        cur.execute(query, parametros)
        resultado = cur.fetchall()
        return resultado 
    except Exception as e:
        print(f"Error al consultar la base de datos: {e}")
        return False
    finally:
        if cur:
            cur.close()
        if conexion:
            conexion.close()      

def comprobar_facturas_viejas(dias = 7, asesoria = None):
    """ comprueba las facturas de más de 7 días o el valor de dias """
    conexion = conectar()
    
    if conexion is None:
        print("Error: No se pudo establecer la conexión.")
        return False
    
    hoy = date.today()
    fecha_limite = date.today() - timedelta(days=dias)
    
    query = "SELECT id, directorio_ia, directorio_dweb FROM despachos_facturas_ia WHERE DATE(created_at) <= %s and deleted_at IS NULL"
    parametros = [fecha_limite]
    
    if asesoria is not None:
        query += " AND despacho = %s"
        parametros.append(asesoria)
    
    query += " ORDER BY id"
        
    try:
        cur = conexion.cursor(dictionary=True, buffered=True)
        cur.execute(query, parametros)
        resultado = cur.fetchall()
        return resultado 
    except Exception as e:
        print(f"Error al consultar la base de datos: {e}")
        return False
    finally:
        if cur:
            cur.close()
        if conexion:
            conexion.close()      
            
def update_job_dweb(datos, total = None, duracion = None):        
    """ Actualiza los datos de la tabla queue_jobs_ia"""
    conexion = conectar()
    if conexion is None:
        print("Error: No se pudo establecer la conexión.")
        return False
    
    job_id_dweb = getattr(datos, 'job_id_diamaweb', None)
    
    if job_id_dweb is None:
        print("Error: Faltan las variables: job_id_dweb.")
        conexion.close()
        return False        
    
    asesoria = getattr(datos, 'asesoria', None)
    
    if asesoria is None:
        print("Error: falta la variable asesoria.")
        conexion.close()
        return False
    
    job_id             = getattr(datos, 'job_id', None)
    ahora              = fecha_hora()
    cliente            = getattr(datos, 'cliente', None)
    directorio_destino = getattr(datos, 'directorio_destino', None)
    zip_path           = getattr(datos, 'zip_path', None)
    posicion_cola      = getattr(datos, 'posicion_cola', None)
    enum_estado        = getattr(datos, 'estado', None)
    zip_path_dweb      = getattr(datos, 'zip_path_dweb', None)
    zip_partes         = getattr(datos, 'zip_partes', 0)
    estado = enum_estado.value if enum_estado is not None else None
    
    print(f"ESTADO \n {estado}" )    
    p_duracion = True
    p_total    = True
    
    if duracion is None:
        p_duracion = False

    if total is None:
        p_total = False
            
        
    query = "UPDATE despachos_facturas_ia SET estado = %s, zip_path = %s, zip_partes = %s, zip_path_dweb = %s, updated_at = %s, directorio_ia = %s, posicion_cola = %s, job_id = %s " 
    parametros = [estado, zip_path, zip_partes, zip_path_dweb, ahora, directorio_destino, posicion_cola, job_id]
    
    if p_duracion:
        query += ", duracion = %s "
        parametros.append(duracion)
    
    if p_total:
        query += ", num_archivos = %s "        
        parametros.append(int(total))
    
    query += " WHERE id = %s" 
    parametros.append(job_id_dweb)

    
    try:
        cur = conexion.cursor()
        cur.execute(query, parametros)
        filas_afectadas = cur.rowcount
        conexion.commit()
        return filas_afectadas > 0
    except Exception as e:
        print(f"Error al actualizar: {e}")
        conexion.rollback()
        return False
    finally:
        conexion.close()

def error_job_dweb(job_id_dweb):        
    """ Marca como error el registro de la base de datos """
    conexion = conectar()
    if conexion is None:
        print("Error: No se pudo establecer la conexión.")
        return False
    
    ahora = fecha_hora()
        
    query = "UPDATE despachos_facturas_ia SET estado = 'error', updated_at = %s WHERE id = %s " 
    parametros = [ahora, job_id_dweb]
    
    try:
        cur = conexion.cursor()
        cur.execute(query, parametros)
        filas_afectadas = cur.rowcount
        conexion.commit()
        return filas_afectadas > 0
    except Exception as e:
        print(f"Error al actualizar: {e}")
        conexion.rollback()
        return False
    finally:
        conexion.close()
        
def update_job_dweb_borrado(job_id_dweb):        
    """ Actualiza los datos de la tabla queue_jobs_ia con la fecha de borrado"""
    conexion = conectar()
    if conexion is None:
        print("Error: No se pudo establecer la conexión.")
        return False
    
    if job_id_dweb is None:
        print("Error: Faltan las variables: job_id_dweb.")
        conexion.close()
        return False        
    
    ahora = fecha_hora()
        
    query = "UPDATE despachos_facturas_ia SET deleted_at = %s WHERE id = %s"  
    parametros = [ahora, job_id_dweb]

    try:
        cur = conexion.cursor()
        cur.execute(query, parametros)
        filas_afectadas = cur.rowcount
        conexion.commit()
        return filas_afectadas > 0
    except Exception as e:
        print(f"Error al actualizar: {e}")
        conexion.rollback()
        return False
    finally:
        conexion.close()
        
def cargar_embeddings_mysql() -> dict:
    """Carga todos los usuarios y sus embeddings desde MySQL organizados por asesoría:

    { "asesoria_1": { "usuario_A": np.array([...]), "usuario_B": np.array([...]) } }
    """
    conexion = None
    try:
        conexion = conectar()
        cursor = conexion.cursor(dictionary=True)
        cursor.execute("SELECT asesoria, usuario, embedding FROM despachos_voz")
        rows = cursor.fetchall()

        speakers = {}
        for row in rows:
            asesoria = row["asesoria"]
            usuario = row["usuario"]
            emb_raw = row["embedding"]

            # Decodificar JSON a lista
            emb_list = (
                json.loads(emb_raw) if isinstance(emb_raw, str) else emb_raw
            )

            if asesoria not in speakers:
                speakers[asesoria] = {}

            # Guardar el embedding como numpy array
            speakers[asesoria][usuario] = np.array(emb_list, dtype=np.float32)

        return speakers

    except Exception as e:
        print(f"Error al cargar embeddings desde MySQL: {e}")
        return {}
    finally:
        if conexion and conexion.is_connected():
            conexion.close()

def guardar_hablante_mysql(asesoria: str, usuario: str, embedding_list: list):
    """Guarda o actualiza la huella de voz de un usuario en MySQL."""
    