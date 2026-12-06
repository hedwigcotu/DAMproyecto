import uuid
from django.db import models
from django.contrib.auth.models import User

class Cliente(models.Model):
    
    user = models.OneToOneField(User, on_delete=models.CASCADE, db_column='user_id', null=True, blank=True, related_name='cliente_perfil')
    
    dni = models.CharField(max_length=100, blank=True, null=True)
    email = models.CharField(max_length=100)
    password = models.CharField(max_length=30)
    nombre = models.CharField(max_length=50, blank=True, null=True)
    apellidos = models.CharField(max_length=100, blank=True, null=True)
    razon_social = models.CharField(max_length=100, blank=True, null=True)
    direccion = models.CharField(max_length=150, blank=True, null=True)
    cp = models.CharField(max_length=5, blank=True, null=True)
    localidad = models.CharField(max_length=150, blank=True, null=True)
    provincia = models.CharField(max_length=75, blank=True, null=True)
    pais = models.CharField(max_length=50, blank=True, null=True)

    class Meta:
        db_table = 'clientes' 

    def __str__(self):
        return f"{self.nombre} {self.apellidos}" if self.nombre else self.email


class Producto(models.Model):
    nombre = models.CharField(max_length=100, blank=True, null=True)
    descripcion = models.TextField(blank=True, null=True)  # Mapea mediumtext
    img = models.CharField(max_length=50, blank=True, null=True)
    precio = models.FloatField(blank=True, null=True)
    stock = models.IntegerField(default=0, blank=True, null=True)

    class Meta:
        db_table = 'productos'  # Mapea con la tabla productos

    def __str__(self):
        return self.nombre or f"Producto #{self.id}"

class Pedido(models.Model):
    # Relación con la tabla clientes usando la columna id_cliente
    token = models.UUIDField(default=uuid.uuid4, unique=True, editable=False), # Token para prevenir duplicados al reintentar envío (INC-01) de una misma transación
    cliente = models.ForeignKey(Cliente, db_column='id_cliente', on_delete=models.PROTECT, related_name='id_cliente')
    fecha = models.DateTimeField(blank=True, null=True)
    descripcion = models.CharField(max_length=250, blank=True, null=True)
    estado = models.IntegerField(default=1)  # 1 Pendiente, 2 Procesando, 3 Entregado
    total = models.DecimalField(max_digits=10, decimal_places=2, default=0.00)

    class Meta:
        db_table = 'pedidos'  # Mapea con la tabla pedidos

    def __str__(self):
        return f"Pedido #{self.id} - Cliente ID: {self.cliente_id}"


class PedidoProducto(models.Model):
    pedido = models.ForeignKey(Pedido, on_delete=models.CASCADE, db_column='id_pedido', related_name='detalles')
    producto = models.ForeignKey(Producto, on_delete=models.CASCADE, db_column='id_producto')
    precio = models.FloatField()
    cantidad = models.IntegerField()

    class Meta:
        db_table = 'pedidos_productos' 
        unique_together = (('pedido', 'producto'),)

    def __str__(self):
        return f"Pedido #{self.pedido_id} - Producto ID: {self.producto_id} (Cant: {self.cantidad})"
        
class Incidencia(models.Model):
    id = models.AutoField(primary_key=True)
    incidencia_padre = models.ForeignKey('self', on_delete=models.SET_NULL, null=True, blank=True, db_column='id_incidencia_padre', related_name='reaperturas')
    cliente = models.ForeignKey('Cliente', on_delete=models.PROTECT, db_column='id_cliente')
    tecnico = models.ForeignKey(User, on_delete=models.SET_NULL, null=True, blank=True, db_column='id_tecnico', limit_choices_to={'groups__name': 'tecnicos'})
    fecha_apertura = models.DateTimeField(auto_now_add=True)
    fecha_cierre = models.DateTimeField(null=True, blank=True)
    descripcion = models.TextField()
    solucion = models.TextField(null=True, blank=True)
    estado = models.IntegerField(default=1)  # 1: Pendiente, 2: Procesando, 3: Cerrado

    class Meta:
        db_table = 'incidencias'

    def __str__(self):
        return f"Incidencia #{self.id} (Estado: {self.estado})"