# Documentación Técnica y Runbook Operativo — SoftWorld Solutions S.L.

**Proyecto Multiplataforma Unificado (Vertical Slice)**  
**Entorno de Desarrollo:** Django 6.1.2 + MySQL 8.0+ / MariaDB 10.5+  
**Versión del Sistema:** v1.0.0-MVP (Release Candidate)  
**Dominio de Aplicación:** Gestión de Clientes, Pedidos Móviles en Movilidad y Reserva de Stock en Tiempo Real.

---

## 1. Gobierno Documental del Sistema

Matriz de gobierno de la documentación del proyecto según los requisitos de ciclo de vida del software (**UT3 / UT4 / UT5**):

| Documento | Audiencia Principal | Evento de Actualización | Propietario / Rol | Propósito y Contenido |
| :--- | :--- | :--- | :--- | :--- |
| **`README.md`** | Evaluación / Devs | Cambio de versión / entorno | Líder de Desarrollo | Guía de instalación rápida, dependencias, base de datos y despliegue local. |
| **`GUIA_USUARIO.md`** | Comercial / Almacén | Nueva versión funcional | Diseñador UX / QA | Manual paso a paso por roles de usuario (caso feliz y pruebas negativas). |
| **`DOCUMENTACION.md`** | Arquitectura / Ops | Cambios en modelos / API | Arquitecto de Software | Especificación técnica, modelo ORM, matriz RBAC y Runbook de operación. |
| **`ADR_001.md`** | Dirección / Tech Lead | Modificación arquitectónica | Arquitecto de Software | Ficha de Decisión de Arquitectura: Selección del Escenario B (Backend Django + API REST). |
| **`RUNBOOK_OPS.md`** | Soporte / Operaciones | Incidencia / Despliegue | DevOps / Operaciones | Mantenimiento, respaldo `.sql`, reintentos e incidencia **DEF-DAM-01**. |

---

## 2. Arquitectura del Sistema y Registro de Decisiones (ADR)

### 2.1. Registro de Decisión de Arquitectura (ADR-001)

* **Contexto:** SoftWorld Solutions operaba con 5 aplicaciones aisladas (*ClientDesk, SalesGo, StockControl, SupportPortal, ReportsLite*) con 18.400 clientes fragmentados y 145.000 pedidos sin ID único.
* **Alternativas Evaluadas:**
  * *Escenario A (Monolito Tradicional):* rápido pero acoplado; dificulta la sincronización móvil offline.
  * *Escenario B (Backend Común API REST + Clientes Heterogéneos) [SELECCIONADO]:* fuente de verdad única en Django + MySQL.
  * *Escenario C (Microservicios Distribuidos):* sobrecarga operativa inasumible para el equipo interno y presupuesto limitado (42.000 €).
* **Decisión:** selección del **Escenario B**. Unifica la base de datos en MySQL y expone la lógica mediante Django ORM y servicios/vistas integradas con Vue 3.
* **Consecuencias:** se reduce la duplicidad de datos, se habilita el trabajo comercial con **tokens de idempotencia** y se mantiene el proyecto dentro del presupuesto estimado (~34.500 €).

---

## 3. Modelo de Datos ORM y Contratos API REST

### 3.1. Esquema Relacional de Entidades Principales

El diagrama físico de referencia en MySQL se incluye como `diagrama_relaciones_django.jpeg` (a continuación se muestra el resumen estructural equivalente, incluyendo la tabla `incidencias` y las relaciones de soporte):

```text
[auth_user] 1 ◄─── (asociado_a / FK user_id) ───► [clientes]
     ▲                                               │         ▲
     │ (1:N via auth_user_groups)                    │ (realiza)│ (reporta)
     ▼                                               ▼         ▼
[auth_group]                                     [pedidos] [incidencias] ◄── (reapertura: id_incidencia_padre)
                                                     │ 1       ▲
                                                     │ (1:N)   │ (asigna_tecnico: id_tecnico)
                                                     ▼         │
                                              [pedidos_productos] ── [auth_user]
                                                     │ (N:1)
                                                     ▼
                                                 [productos] (img, stock)
```

**Nota de reconciliación esquema físico vs. ORM:** en el diagrama exportado de MySQL aparecen `id_cliente`, `id_pedido`, `id_producto`, `img` en `productos`, `descripcion` en `pedidos`, `password` en `clientes` y `float` en `precio` (además de `varchar` en `token`). Si tu `models.py` usa convenciones de Django (`cliente_id`, `DecimalField`, `UUIDField`), documenta los nombres de columna con `db_column` y evita duplicar contraseñas fuera de `auth_user`.

### 3.2. Especificación de Modelos Django (`models.py`)

1. **`Cliente` (`clientes`)**:
   * `id`: `AutoField(primary_key=True)` (ID Único Global).
   * `user`: `OneToOneField(User, on_delete=CASCADE, null=True)` (vinculación con `auth_user`; en el esquema físico figura como `user_id` / `asociado_a`).
   * `dni`: `CharField(max_length=100, unique=True)`.
   * `email`: `CharField(max_length=100, unique=True)`.
   * `nombre`, `apellidos`, `razon_social`, `direccion`, `cp`, `localidad`, `provincia`, `pais`.
   * *Esquema físico:* incluye además `password` (revisar si es residual de migración/importación).
2. **`Producto` (`productos`)**:
   * `id`: `AutoField(primary_key=True)`.
   * `nombre`: `CharField(max_length=255, unique=True)`.
   * `descripcion`: `TextField()` (`mediumtext` en MySQL).
   * `img`: `CharField(max_length=..., blank=True, null=True)` (ruta/nombre de imagen en el esquema físico).
   * `precio`: `DecimalField(max_digits=10, decimal_places=2)` (`float` en el diagrama físico).
   * `stock`: `IntegerField()` (existencias actualizadas atómicamente).
3. **`Pedido` (`pedidos`)**:
   * `id`: `AutoField(primary_key=True)`.
   * `cliente`: `ForeignKey(Cliente, on_delete=PROTECT)` (`id_cliente` en el esquema físico).
   * `token`: `UUIDField(unique=True, default=uuid.uuid4)` (`varchar` en el diagrama físico; garantía de idempotencia).
   * `fecha`: `DateTimeField(auto_now_add=True)`.
   * `descripcion`: `CharField(...)` (presente en el diagrama físico si se almacena nota/observación).
   * `estado`: `IntegerField(choices=[(1, 'Pendiente'), (2, 'Procesando'), (3, 'Entregado'), (4, 'Cancelado')])` (`tinyint`; mapeado en vistas mediante `MAPA_ESTADOS` con claves normalizadas en minúsculas).
   * `total`: `DecimalField(max_digits=10, decimal_places=2)`.
4. **`PedidoProducto` (`pedidos_productos`)**:
   * `pedido`: `ForeignKey(Pedido, related_name='detalles', on_delete=CASCADE)` (`id_pedido` en el esquema físico).
   * `producto`: `ForeignKey(Producto, on_delete=PROTECT)` (`id_producto` en el esquema físico).
   * `cantidad`: `IntegerField()`.
   * `precio`: `DecimalField(max_digits=10, decimal_places=2)` (`float` en el diagrama físico).
5. **`Incidencia` (`incidencias`)**:
   * `id`: `AutoField(primary_key=True)`.
   * `incidencia_padre`: `ForeignKey('self', on_delete=SET_NULL, null=True, blank=True)` (`id_incidencia_padre`, relación `reapertura`).
   * `cliente`: `ForeignKey(Cliente, on_delete=PROTECT)` (`id_cliente`, relación `reporta`).
   * `tecnico`: `ForeignKey(User, on_delete=SET_NULL, null=True, blank=True)` (`id_tecnico`, relación `asigna_tecnico`).
   * `fecha_apertura`, `fecha_cierre`: `DateTimeField()`.
   * `descripcion`, `solucion`: `TextField()` (`mediumtext` en MySQL).
   * `estado`: `IntegerField()` (`tinyint`).

---

## 4. Matriz de Seguridad y Control de Acceso por Roles (RBAC)

El acceso a las vistas de Django está protegido por el decorador personalizado `@requiere_grupos(*grupos)`, validando la pertenencia del usuario a los registros de `auth_group`:

| Rol / Grupo (`auth_group`) | Módulo Usuarios | Módulo Clientes | Módulo Pedidos | Módulo Almacén | Módulo Incidencias |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Dirección** *(Superusuario)* | **Crear/Editar/Borrar** | Consultar/Editar | Consultar/Borrar | Consultar/Editar | Consultar/Borrar |
| **Administración** | Sin acceso | **Crear/Editar/Borrar** | Consultar/Borrar | Consultar | Consultar/Editar |
| **Comercial** | Sin acceso | **Crear/Editar** | **Crear/Editar** *(incluye transiciones autorizadas en `pedidos_cambiar_estado`)* | Consultar | Sin acceso |
| **Soporte** | Sin acceso | Consultar | Consultar | Sin acceso | **Crear/Editar/Reabrir** |
| **Almacén** | Sin acceso | Sin acceso | Consultar | **Crear/Editar/Borrar** | Sin acceso |
| **Clientes Finales** | Sin acceso | Ver mi perfil | Ver mis pedidos | Sin acceso | Ver mis tickets |

---

## 5. Runbook Operativo y Gestión de Incidencias

### 5.1. Procedimiento de Respaldo y Restauración de Base de Datos

* **Generar Backup Completo:**

```bash
mysqldump -u root -p salome_dbproyecto > "backup_salome_$(date +%Y%m%d).sql"
```

* **Restaurar Dataset Sintético Inicial:**

```bash
mysql -u root -p salome_dbproyecto < salome_dbproyecto.sql
```

### 5.2. Protocolo de Resolución de la Incidencia Crítica `DEF-DAM-01`

#### Descripción de la Incidencia
* **Hecho:** el cliente o comercial confirma la reserva en la interfaz, pero la base de datos mantiene el pedido en estado "Pendiente" o la petición sufre un *timeout* de red superior a 3 segundos.
* **Riesgo:** generación de pedidos duplicados o reservas dobles de existencias si el comercial vuelve a pulsar el botón de envío.

#### Mecanismo de Defensa e Idempotencia en Código (`views.py`)

1. **Aislamiento Transaccional Atómico:** la vista utiliza `with transaction.atomic():` junto con `select_for_update()` sobre la tabla de productos. Si la conexión cae o se supera el *timeout*, Django revierte la transacción (`transaction.set_rollback(True)`), deshaciendo el pedido y conservando el stock.
2. **Control por Token UUID Unívoco:** el formulario genera un `token` UUIDv4. Al reintentar la petición, se comprueba su existencia antes de insertar:

```python
if Pedido.objects.filter(token=token).exists():
    messages.info(request, "Este pedido ya había sido registrado anteriormente.")
    return redirect("pedidos_list")
```

**Resultado:** se bloquea la duplicación, la base de datos mantiene la consistencia y el sistema responde de forma idempotente sin descontar stock de más.

---

## 6. Indicadores de Calidad y Observabilidad (KPIs)

| Métrica / KPI | Fórmula / Cálculo | Fuente | Umbral Objetivo | Acción en caso de desvío |
| :--- | :--- | :--- | :--- | :--- |
| **Tiempo de Respuesta (RNF-03)** | Latencia p95 en peticiones HTTP | Logs de Django / Gunicorn / WSGI | **< 2,0 segundos** | Revisar índices en MySQL (`KEY token`) y consultas ORM. |
| **Tasa de Pedidos Duplicados** | `Count(pedidos con token idéntico)` | Tabla `pedidos` | **0 % (Cero)** | Alerta crítica: revisar interceptor UUID y restricciones `UNIQUE`. |
| **Tasa de Errores de Stock** | `Intentos de compra sin stock / Total` | Exception Logs | **< 1 %** | Sincronizar stock en tiempo real y validar bloqueos. |
| **Cumplimiento Accesibilidad** | Auditoría Lighthouse / WCAG 2.1 | Pruebas QA | **100 % Cumplido (AA)** | Bloquear PR en pipeline CI/CD si falla. |

---

*Fin de la Documentación Técnica v1.0.0-MVP — SoftWorld Solutions S.L.*

