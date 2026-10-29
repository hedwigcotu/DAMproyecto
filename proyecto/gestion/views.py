from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth.decorators import login_required
from django.contrib.auth import authenticate, login
from django.db import transaction
from django.contrib.auth.models import User, Permission, Group
from django.contrib import messages
from django.core.files.storage import FileSystemStorage
from django.conf import settings
import os

from .models import Cliente, Producto, Pedido, Incidencia, PedidoProducto

def login_view(request):

    if request.method == 'POST':
        usuario_form = request.POST.get('username')
        password_form = request.POST.get('password')
        
        user = authenticate(request, username=usuario_form, password=password_form)
        
        if user is not None:
            login(request, user)
            return redirect('dashboard')
        else:
            error_msg = "Usuario o contraseña incorrectos."
            return render(request, 'gestion/login.html', {'error': error_msg})
            
    return render(request, 'gestion/login.html')

@login_required(login_url='/admin/login/')
def dashboard_view(request):
    
    context = {
        'total_clientes': Cliente.objects.count(),
        'total_productos': Producto.objects.count(),
        'total_pedidos': Pedido.objects.count(),
        'total_incidencias': Incidencia.objects.count(),
    }
    return render(request, 'gestion/admin/dashboard.html', context)


@login_required(login_url='/')
def usuarios_list(request):
    
    usuarios = User.objects.all().prefetch_related('groups')
    
    return render(request, 'gestion/admin/usuarios/list.html', {
        'usuarios': usuarios, 
        'accion': 'Listado'
    })

@login_required(login_url='/')
def usuarios_add(request):
    permisos = Permission.objects.all()
    grupos = Group.objects.all() 
    if request.method == 'POST':
        username = request.POST.get('username')
        email = request.POST.get('email')
        password = request.POST.get('password')
        permisos_seleccionados = request.POST.getlist('permissions')
        grupos_seleccionados = request.POST.getlist('groups')
        
        if User.objects.filter(username=username).exists():
            messages.error(request, 'El nombre de usuario ya existe.')
        else:
            usuario = User.objects.create_user(username=username, email=email, password=password)
            usuario.user_permissions.set(permisos_seleccionados)
            usuario.groups.set(grupos_seleccionados)
            messages.success(request, 'Usuario creado correctamente.')
            return redirect('usuarios_list')
            
    return render(request, 'gestion/admin/usuarios/add.html', {
            'accion': 'Crear', 
            'usuario': None, 
            'permisos': permisos,
            'grupos': grupos
        })

@login_required(login_url='/')
def usuarios_edit(request, user_id):
    usuario = get_object_or_404(User, pk=user_id)
    permisos = Permission.objects.all()
    grupos = Group.objects.all()
    if request.method == 'POST':
        usuario.username = request.POST.get('username')
        usuario.email = request.POST.get('email')
        password = request.POST.get('password')
        permisos_seleccionados = request.POST.getlist('permissions')
        grupos_seleccionados = request.POST.getlist('groups')
        
        if password:
            usuario.set_password(password)
        usuario.save()
        
        usuario.user_permissions.set(permisos_seleccionados)
        usuario.groups.set(grupos_seleccionados)
        
        messages.success(request, 'Usuario actualizado correctamente.')
        return redirect('usuarios_list')
        
    return render(request, 'gestion/admin/usuarios/add.html', {
        'accion': 'Editar', 
        'usuario': usuario, 
        'permisos': permisos,
        'grupos': grupos
    })

@login_required(login_url='/')
def usuarios_del(request, user_id):
    usuario = get_object_or_404(User, pk=user_id)
    if request.method == 'POST':
        usuario.delete()
        messages.success(request, 'Usuario eliminado correctamente.')
        return redirect('usuarios_list')
    return render(request, 'gestion/admin/usuarios/del.html', {'usuario': usuario})

@login_required(login_url='/')
def clientes_list(request):
    clientes = Cliente.objects.all()
    return render(request, 'gestion/admin/clientes/list.html', {
        'clientes': clientes,
        'accion': 'Listado'
    })

@login_required(login_url='/')
@transaction.atomic
def clientes_add(request):
    if request.method == 'POST':
        try:
            username = request.POST.get('username')
            password = request.POST.get('password')
            email = request.POST.get('email')
            nombre = request.POST.get('nombre')
            apellidos = request.POST.get('apellidos')
        
            # Compruebo si el usuario ya existe 
            if User.objects.filter(username=username).exists():
                messages.error(request, f"El nombre de usuario '{username}' ya está en uso. Por favor, elige otro.")
                return redirect('clientes_add')

            # Compruebo si el email ya existe
            if User.objects.filter(email=email).exists():
                messages.error(request, f"El correo electrónico '{email}' ya está registrado.")
                return redirect('clientes_add')
        
            # Creo el usuario en auth_user
            user = User.objects.create_user(
                username=username,
                email=email,
                password=password,
                first_name=nombre,
                last_name=apellidos
            )

            # Añado al grupo de clientes finales
            grupo_clientes, _ = Group.objects.get_or_create(name='Clientes Finales')
            user.groups.add(grupo_clientes)

            # Creo en la tabla clientes
            Cliente.objects.create(
                user=user, 
                dni=request.POST.get('dni'),
                email=email,
                nombre=nombre,
                apellidos=apellidos,
                razon_social=request.POST.get('razon_social'),
                direccion=request.POST.get('direccion'),
                cp=request.POST.get('cp'),
                localidad=request.POST.get('localidad'),
                provincia=request.POST.get('provincia'),
                pais=request.POST.get('pais'),
            )
            
            messages.success(request, 'Cliente y usuario de acceso creados correctamente.')
            return redirect('clientes_list')
        
        except Exception as e:
            messages.error(request, f"Hubo un error y no se pudo guardar el registro: {e}")
            return redirect('clientes_add')

    return render(request, 'gestion/admin/clientes/add.html', {
        'accion': 'Crear',
        'cliente': None
    })
    
@login_required(login_url='/')
@transaction.atomic
def clientes_edit(request, user_id):
    
    cliente = get_object_or_404(Cliente, pk=user_id)
    
    if request.method == 'POST':
        try:
            password = request.POST.get('password')
            email = request.POST.get('email')
            username = request.POST.get('username')
            
            # Comprobación email
            if cliente.user:
                if User.objects.filter(email=email).exclude(pk=cliente.user.pk).exists():
                    messages.error(request, f"El correo electrónico '{email}' ya está registrado por otro usuario.")
                    return render(request, 'gestion/admin/clientes/add.html', {'accion': 'Editar', 'cliente': cliente})

            cliente.dni          = request.POST.get('dni')
            cliente.email        = email
            cliente.nombre       = request.POST.get('nombre')
            cliente.apellidos    = request.POST.get('apellidos')
            cliente.razon_social = request.POST.get('razon_social')
            cliente.direccion    = request.POST.get('direccion')
            cliente.cp           = request.POST.get('cp')
            cliente.localidad    = request.POST.get('localidad')
            cliente.provincia    = request.POST.get('provincia')
            cliente.pais         = request.POST.get('pais')
            
            cliente.save()

            
            if cliente.user:
                
                if User.objects.filter(username=username).exclude(pk=cliente.user.pk).exists():
                    messages.error(request, f"El nombre de usuario '{username}' ya está registrado por otro usuario.")
                    return render(request, 'gestion/admin/clientes/add.html', {'accion': 'Editar', 'cliente': cliente})
                
                user = cliente.user
                user.email = email
                user.username = username
                user.first_name = request.POST.get('nombre')
                user.last_name = request.POST.get('apellidos')
                                    
                if password:
                    user.set_password(password) # Cifrado seguro de la nueva contraseña
                    
                user.save()

            messages.success(request, 'Cliente modificado correctamente.')
            return render(request, 'gestion/admin/clientes/add.html', {'accion': 'Editar', 'cliente': cliente})
        
        except Exception as e:
            messages.error(request, f"Hubo un error y no se pudo guardar el registro: {e}")
            return render(request, 'gestion/admin/clientes/add.html', {'accion': 'Editar', 'cliente': cliente})

    return render(request, 'gestion/admin/clientes/add.html', {
        'accion': 'Editar',
        'cliente': cliente
    })
        
@login_required(login_url='/')
def clientes_del(request, user_id):
    cliente = get_object_or_404(Cliente, pk=user_id)
    
    if request.method == 'POST':
        
        if cliente.user:
            cliente.user.delete()
        else:
            cliente.delete()
            
        messages.success(request, 'Cliente eliminado correctamente.')
        return redirect('clientes_list')
        
    return render(request, 'gestion/admin/clientes/del.html', {
        'cliente': cliente
    })
    
@login_required(login_url='/')
def productos_list(request):
    productos = Producto.objects.all().order_by('-id')
    return render(request, 'gestion/admin/productos/list.html', {
        'productos': productos,
        'accion': 'Listado'
    })

@login_required(login_url='/')
@transaction.atomic
def productos_add(request):
    if request.method == 'POST':
        try:
            nombre = request.POST.get('nombre')
            descripcion = request.POST.get('descripcion')
            precio = request.POST.get('precio')
            stock = request.POST.get('stock')
            
            img_ruta = ""
            if 'img' in request.FILES:
                img_file = request.FILES['img']
                fs = FileSystemStorage(location=os.path.join(settings.MEDIA_ROOT, 'productos'))
                filename = fs.save(img_file.name, img_file)
                img_ruta = f"productos/{filename}"

            if Producto.objects.filter(nombre=nombre).exists():
                messages.error(request, f"El producto '{nombre}' ya existe.")
                return render(request, 'gestion/admin/productos/add.html', {'accion': 'Crear'})

            Producto.objects.create(
                nombre=nombre,
                descripcion=descripcion,
                img=img_ruta,
                precio=precio,
                stock=stock
            )

            messages.success(request, 'Producto creado correctamente.')
            return redirect('productos_list')

        except Exception as e:
            messages.error(request, f"Error al crear el producto: {e}")
            return render(request, 'gestion/admin/productos/add.html', {'accion': 'Crear'})

    return render(request, 'gestion/admin/productos/add.html', {
        'accion': 'Crear'
    })

@login_required(login_url='/')
@transaction.atomic
def productos_edit(request, producto_id):
    producto = get_object_or_404(Producto, pk=producto_id)

    if request.method == 'POST':
        try:
            nombre = request.POST.get('nombre')
            descripcion = request.POST.get('descripcion')
            precio = request.POST.get('precio')
            stock = request.POST.get('stock')

            if Producto.objects.filter(nombre=nombre).exclude(pk=producto.pk).exists():
                messages.error(request, f"Ya existe otro producto con el nombre '{nombre}'.")
                return render(request, 'gestion/admin/productos/add.html', {'accion': 'Editar', 'producto': producto})

            producto.nombre = nombre
            producto.descripcion = descripcion
            
            if 'img' in request.FILES:
                img_file = request.FILES['img']
                fs = FileSystemStorage(location=os.path.join(settings.MEDIA_ROOT, 'productos'))
                filename = fs.save(img_file.name, img_file)
                producto.img = f"productos/{filename}"

            producto.precio = precio
            producto.stock = stock
            producto.save()

            messages.success(request, 'Producto modificado correctamente.')
            return redirect('productos_list')

        except Exception as e:
            messages.error(request, f"Error al actualizar el producto: {e}")
            return render(request, 'gestion/admin/productos/add.html', {'accion': 'Editar', 'producto': producto})

    return render(request, 'gestion/admin/productos/add.html', {
        'accion': 'Editar',
        'producto': producto
    })            
    
@login_required(login_url='/')
@transaction.atomic
def productos_del(request, producto_id):
    producto = get_object_or_404(Producto, pk=producto_id)
    
    if request.method == 'POST':
        try:
            producto.delete()
            messages.success(request, 'Producto eliminado correctamente.')
            return redirect('productos_list')
        except Exception as e:
            messages.error(request, f"Hubo un error al eliminar el producto: {e}")
            return redirect('productos_list')
        
    return render(request, 'gestion/admin/productos/del.html', {
        'producto': producto
    })    
    
@login_required(login_url='/')
def pedidos_list(request):
    pedidos = Pedido.objects.select_related('cliente').all().order_by('-id')
    return render(request, 'gestion/admin/pedidos/list.html', {
        'pedidos': pedidos,
        'accion': 'Listado'
    })

@login_required(login_url='/')
@transaction.atomic
def pedidos_add(request):
    clientes = Cliente.objects.all()
    productos = Producto.objects.all()

    if request.method == 'POST':
        try:
            id_cliente = request.POST.get('cliente')
            estado = request.POST.get('estado')
            cliente = get_object_or_404(Cliente, pk=id_cliente)
            total_pedido = 0.00

            pedido = Pedido.objects.create(
                cliente=cliente,
                estado=estado,
                total=total_pedido
            )

            productos_ids = request.POST.getlist('productos[]')
            cantidades = request.POST.getlist('cantidades[]')
            precios_unidad = request.POST.getlist('precios[]')

            for prod_id, cantidad, precio_modificado in zip(productos_ids, cantidades, precios_unidad):
                cant = int(cantidad or 0)
                if prod_id and cant > 0:
                    producto = Producto.objects.get(pk=prod_id)
                    precio_unit = float(precio_modificado) if precio_modificado else float(producto.precio)
                    
                    subtotal = precio_unit * cant
                    total_pedido += subtotal

                    PedidoProducto.objects.create(
                        pedido=pedido,
                        producto=producto,
                        cantidad=cant,
                        precio=precio_unit  # Precio indicado en formulario, por defecto el precio del producto si no se modifica
                    )

            pedido.total = total_pedido
            pedido.save()

            messages.success(request, 'Pedido creado correctamente.')
            return redirect('pedidos_list')

        except Exception as e:
            messages.error(request, f"Error al crear el pedido: {e}")
            return render(request, 'gestion/admin/pedidos/add.html', {
                'accion': 'Crear',
                'clientes': clientes,
                'productos': productos
            })

    return render(request, 'gestion/admin/pedidos/add.html', {
        'accion': 'Crear',
        'clientes': clientes,
        'productos': productos
    })
            
@login_required(login_url='/')
@transaction.atomic
def pedidos_edit(request, pedido_id):
    pedido = get_object_or_404(Pedido, pk=pedido_id)
    clientes = Cliente.objects.all()
    productos = Producto.objects.all()

    if request.method == 'POST':
        try:
            id_cliente = request.POST.get('cliente')
            estado = request.POST.get('estado')
            cliente = get_object_or_404(Cliente, pk=id_cliente)

            # Actualizamos los datos generales del pedido
            pedido.cliente = cliente
            pedido.estado = estado
            pedido.save()

            # Eliminamos los detalles anteriores para recrearlos con los nuevos cambios
            pedido.detalles.all().delete()

            productos_ids = request.POST.getlist('productos[]')
            cantidades = request.POST.getlist('cantidades[]')
            precios_unidad = request.POST.getlist('precios[]')

            total_pedido = 0.00

            for prod_id, cantidad, precio_modificado in zip(productos_ids, cantidades, precios_unidad):
                cant = int(cantidad or 0)
                if prod_id and cant > 0:
                    producto = Producto.objects.get(pk=prod_id)
                    precio_unit = float(precio_modificado) if precio_modificado else float(producto.precio)
                    
                    subtotal = precio_unit * cant
                    total_pedido += subtotal

                    PedidoProducto.objects.create(
                        pedido=pedido,
                        producto=producto,
                        cantidad=cant,
                        precio=precio_unit
                    )

            pedido.total = total_pedido
            pedido.save()

            messages.success(request, 'Pedido modificado correctamente.')
            return redirect('pedidos_list')

        except Exception as e:
            transaction.set_rollback(True)
            
            messages.error(request, f"Error al actualizar el pedido: {e}")
            return render(request, 'gestion/admin/pedidos/add.html', {
                'accion': 'Editar',
                'pedido': pedido,
                'clientes': clientes,
                'productos': productos
            })

    return render(request, 'gestion/admin/pedidos/add.html', {
        'accion': 'Editar',
        'pedido': pedido,
        'clientes': clientes,
        'productos': productos
    })
        
@login_required(login_url='/')
@transaction.atomic
def pedidos_del(request, pedido_id):
    pedido = get_object_or_404(Pedido, pk=pedido_id)
    
    if request.method == 'POST':
        try:
            pedido.delete()
                
            messages.success(request, 'Pedido eliminado correctamente.')
            return redirect('pedidos_list')
            
        except Exception as e:
            messages.error(request, f"Hubo un error al eliminar el pedido: {e}")
            return redirect('pedidos_list')
        
    return render(request, 'gestion/admin/pedidos/del.html', {
        'pedido': pedido
    })