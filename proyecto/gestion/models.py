from django.db import models

class Cliente(models.Model):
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


class Usuario(models.Model):
    departamento = models.CharField(max_length=50)
    permisos = models.CharField(max_length=50, default='1')
    nombre = models.CharField(max_length=50, blank=True, null=True)
    apellidos = models.CharField(max_length=100, blank=True, null=True)
    telefono = models.CharField(max_length=15, blank=True, null=True)
    email = models.CharField(max_length=100)
    password = models.CharField(max_length=50)

    class Meta:
        db_table = 'usuarios'  # Mapea con la tabla usuarios internos

    def __str__(self):
        return f"{self.nombre} ({self.departamento})"


class Pedido(models.Model):
    # Relación con la tabla clientes usando la columna id_cliente
    cliente = models.ForeignKey(Cliente, db_column='id_cliente', on_delete=models.RESTRICT, related_name='pedidos')
    fecha = models.DateTimeField(blank=True, null=True)
    descripcion = models.CharField(max_length=250, blank=True, null=True)
    estado = models.IntegerField(default=1)  # 1 Pendiente, 2 Procesando, 3 Entregado

    class Meta:
        db_table = 'pedidos'  # Mapea con la tabla pedidos

    def __str__(self):
        return f"Pedido #{self.id} - Cliente ID: {self.cliente_id}"


class PedidoProducto(models.Model):
    pedido = models.ForeignKey(Pedido, db_column='id_pedido', on_delete=models.CASCADE, related_name='detalles')
    producto = models.ForeignKey(Producto, db_column='id_producto', on_delete=models.RESTRICT, related_name='en_pedidos')
    precio = models.FloatField()
    cantidad = models.IntegerField()

    class Meta:
        db_table = 'pedidos_productos' 
        managed = False

    def __str__(self):
        return f"Pedido #{self.pedido_id} - Producto ID: {self.producto_id} (Cant: {self.cantidad})"
        
class Incidencia(models.Model):
    id_incidencia_padre = models.IntegerField(blank=True, null=True)
    cliente = models.ForeignKey(Cliente, db_column='id_cliente', on_delete=models.CASCADE, related_name='incidencias')
    tecnico = models.ForeignKey(Usuario, db_column='id_tecnico', on_delete=models.CASCADE, related_name='incidencias_atendidas')
    fecha_apertura = models.DateTimeField()
    fecha_cierre = models.DateTimeField()
    descripcion = models.TextField()  
    solucion = models.TextField()     
    estado = models.IntegerField(default=1)  # 1 Pendiente, 2 Procesando, 3 Cerrado

    class Meta:
        db_table = 'incidencias'  # Mapea con la tabla incidencias

    def __str__(self):
        return f"Incidencia #{self.id} (Estado: {self.estado})"