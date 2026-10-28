from django.contrib import admin
from .models import Cliente, Producto, Usuario, Pedido, Incidencia, PedidoProducto

# Register your models here.

admin.site.register(Cliente)
admin.site.register(Producto)
admin.site.register(Usuario)
admin.site.register(Pedido)
admin.site.register(Incidencia)
admin.site.register(PedidoProducto)
