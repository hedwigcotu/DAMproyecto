# Runbook Operativo — SoftWorld Solutions S.L.

**Sistema:** Vertical Slice (Django 6.1.2 + MySQL 8.0+ / MariaDB 10.5+ + Vue 3 / Tailwind CSS)  
**Audiencia:** Soporte, Operaciones y Despliegue (incluyendo entorno tipo Alwaysdata)

---

## 1. Respaldo y Restauración de Base de Datos

### Generar backup completo
```bash
mysqldump -u usuario_db -p salome_dbproyecto > "backup_salome_$(date +%Y%m%d).sql"
```

### Restaurar dataset inicial / de pruebas
```bash
mysql -u usuario_db -p salome_dbproyecto < salome_dbproyecto.sql
```

*(Comprueba siempre antes de restaurar que el archivo coincide con la versión del esquema y evita sobrescribir datos productivos sin copia previa).*

---

## 2. Verificación Rápida de Entorno y Despliegue

1. Activar el entorno virtual (`venv`) y verificar dependencias:
   ```bash
   pip install -r requirements.txt
   python manage.py check
   ```
2. Confirmar que `requirements.txt` no arrastra herramientas exclusivas de túnel local (como `ngrok`) ni paquetes duplicados.
3. En producción (por ejemplo, **Alwaysdata**), verificar `DEBUG=False`, `ALLOWED_HOSTS`, configuración de `DATABASES`, estáticos y carpeta `media/`.

---

## 3. Protocolo de Incidencia Crítica: `DEF-DAM-01`

### Síntoma
El usuario confirma un pedido en la interfaz, pero la respuesta sufre un *timeout* (> 3 s) o queda en estado `Pendiente`, con riesgo de reenvío duplicado.

### Controles y mitigación
1. **Transacción atómica:** creación de pedidos bajo `transaction.atomic()` y bloqueo de filas (`select_for_update()`) en productos para evitar carreras de stock; rollback automático ante fallo.
2. **Idempotencia por `token` UUID:** comprobar si ya existe un `Pedido` con ese `token` antes de insertar o descontar existencias.
3. **Estados y RBAC:** validar que `MAPA_ESTADOS` use claves normalizadas en minúsculas y que los grupos en `requiere_grupos` (incluyendo `Comercial` donde aplique en `pedidos_cambiar_estado`) estén alineados con la matriz de permisos.

### Pasos de triage en incidencia
1. Revisar logs de aplicación y servidor WSGI/HTTP buscando *timeouts*, `IntegrityError` por `token` duplicado o `OperationalError` de bloqueo.
2. Consultar en MySQL si existen pedidos con el mismo `token` y comparar el `stock` de `productos` frente a `pedidos_productos`.
3. Si hubo corte a mitad de transacción, verificar que no quedó un pedido huérfano; si el reintento fue idempotente, confirmar al usuario sin volver a descontar stock.

---

## 4. Escalonamiento y Observabilidad

* **KPIs de control:** latencia p95 `< 2,0 s`, tasa de pedidos duplicados `0 %`, tasa de errores de stock `< 1 %`.
* **Escalonamiento:** soporte registra evidencia (hora, usuario, `token` UUID, captura) → DevOps/Operaciones revisa BD y logs → Desarrollo valida corrección en ORM/vistas y actualiza `DOCUMENTACION.md`.
