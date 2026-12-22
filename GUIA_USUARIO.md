# Guía de Usuario — Vertical Slice (SoftWorld Solutions S.L.)

Esta guía describe los flujos operativos clave implementados en el prototipo funcional en Django 6.1.2 + MySQL para **SoftWorld Solutions S.L.**, pensada para la demostración técnica de la **UT5**.

---

## Flujo 1: Gestión Comercial en Movilidad (Rol Comercial)

### Paso 1: Autenticación
1. Navega a la URL de la aplicación (por ejemplo, `http://127.0.0.1:8000/` en local o tu dominio de despliegue).
2. Inicia sesión con el usuario comercial `balu_comercial` y la contraseña `admin` *(credenciales de demostración; cambiar para produccion)*.
3. El sistema redirigirá al **Dashboard Comercial**.

### Paso 2: Alta de Cliente con Validación Unificada (RF-01)
1. En el menú lateral, haz clic en **Clientes** y pulsa **+ Nuevo Cliente**.
2. Completa los datos obligatorios (Nombre, Apellidos, DNI/CIF, Email, Dirección).
3. Haz clic en **Guardar**: el sistema vincula automáticamente la ficha con la cuenta nativa `auth_user` y el grupo `Clientes Finales`.

### Paso 3: Registro de Pedido con Token de Idempotencia (RF-02 / RF-03)
1. Ve a **Pedidos → + Nuevo Pedido**.
2. Selecciona un cliente del desplegable.
3. Comprueba que el formulario (integrado con Vue 3) genera automáticamente un **Token UUID unívoco** en segundo plano.
4. Selecciona varios productos del catálogo e indica las cantidades.
5. Haz clic en **Confirmar Pedido**: la vista ejecuta una transacción atómica (`transaction.atomic()`) que registra el pedido y **descuenta inmediatamente las unidades del stock de Almacén**.

---

## Flujo 2: Gobernanza y Administración (Rol Dirección)

### Paso 1: Acceso Administrativo
1. Inicia sesión con la cuenta `admin` y la contraseña `admin`.
2. El Dashboard mostrará las **métricas globales** consolidando los datos cargados en el entorno de demostración (por ejemplo, 60 clientes, 120 productos y 180 pedidos).

### Paso 2: Control del Censo de Usuarios y Seguridad RBAC
1. Accede al menú **Usuarios** (restringido mediante `requiere_grupos`).
2. Audita la plantilla de empleados (por ejemplo, 72 empleados en el dataset de prueba) y verifica sus asignaciones a los 6 grupos de acceso (`auth_group`): `Dirección`, `Administración`, `Comercial`, `Almacén`, `Soporte` y `Clientes Finales`.

### Paso 3: Transiciones de Estado de Pedidos
1. Entra en el detalle o listado de **Pedidos**.
2. Cambia el estado del pedido usando el flujo de `pedidos_cambiar_estado` (con claves normalizadas en minúsculas en `MAPA_ESTADOS` y permisos acordes a los roles autorizados).
3. Verifica que, si el pedido se cancela, el stock se repone de forma coherente.

---

##  Flujo 3: Escenarios de Excepción y Pruebas Negativas

### Escenario A: Intento de Registro de Cliente Duplicado
1. Intenta dar de alta un cliente utilizando un DNI o correo electrónico ya existente en el sistema.
2. **Resultado esperado:** la validación (`_validar_datos_cliente`) intercepta el intento, cancela la inserción y muestra una alerta (`messages.error`).

### Escenario B: Intento de Compra sin Stock Suficiente
1. Intenta crear un pedido solicitando una cantidad superior a las existencias disponibles de un producto.
2. **Resultado esperado:** la vista rechaza la operación, ejecuta rollback (`transaction.set_rollback(True)`) y evita la corrupción del stock.

### Escenario C: Reintento de Formulario (Corte de Cobertura Móvil — INC-01)
1. Simula el reenvío de un formulario de pedido con un `token` UUID ya registrado en la base de datos.
2. **Resultado esperado:** el sistema detecta el token duplicado y devuelve una respuesta idempotente sin crear un segundo pedido ni volver a descontar stock.
