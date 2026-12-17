from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth.decorators import login_required
from django.contrib.auth import authenticate, login
from django.db import IntegrityError, transaction
from django.contrib.auth.models import User, Permission, Group
from django.contrib import messages
from django.core.files.storage import FileSystemStorage
from django.conf import settings
from django.utils import timezone
from django.db.models import F
from django.db.models.deletion import ProtectedError, RestrictedError
import os
import uuid
from decimal import Decimal, InvalidOperation

from .models import Cliente, Producto, Pedido, Incidencia, PedidoProducto


MAPA_ESTADOS = {
    '1': 1,
    '2': 2,
    '3': 3,
    'Pendiente': 1,
    'Procesando': 2,
    'Entregado': 3,
    'Completado': 3,
    'Cancelado': 4, 
}

def _validar_datos_cliente(username, email, dni, cliente_actual=None):
    """Comprueba duplicados de username, email y dni excluyendo el registro actual si se edita."""
    errores = []
    user_actual = cliente_actual.user if cliente_actual else None

    if username:
        qs_user = User.objects.filter(username__iexact=username)
        if user_actual:
            qs_user = qs_user.exclude(pk=user_actual.pk)
        if qs_user.exists():
            errores.append(f"El nombre de usuario '{username}' ya está en uso.")

    if email:
        qs_user_email = User.objects.filter(email__iexact=email)
        qs_cli_email = Cliente.objects.filter(email__iexact=email)
        if user_actual:
            qs_user_email = qs_user_email.exclude(pk=user_actual.pk)
        if cliente_actual:
            qs_cli_email = qs_cli_email.exclude(pk=cliente_actual.pk)
        if qs_user_email.exists() or qs_cli_email.exists():
            errores.append(f"El correo electrónico '{email}' ya está registrado.")

    if dni:
        qs_dni = Cliente.objects.filter(dni__iexact=dni)
        if cliente_actual:
            qs_dni = qs_dni.exclude(pk=cliente_actual.pk)
        if qs_dni.exists():
            errores.append(f"El DNI '{dni}' ya está registrado en otro cliente.")

    return errores


def _extraer_datos_post(post_data):
    """Normaliza y extrae los campos del formulario de cliente."""
    return {
        'username': (post_data.get('username') or '').strip(),
        'password': post_data.get('password') or '',
        'email': (post_data.get('email') or '').strip().lower(),
        'dni': (post_data.get('dni') or '').strip().upper(),
        'nombre': (post_data.get('nombre') or '').strip(),
        'apellidos': (post_data.get('apellidos') or '').strip(),
        'razon_social': (post_data.get('razon_social') or '').strip(),
        'direccion': (post_data.get('direccion') or '').strip(),
        'cp': (post_data.get('cp') or '').strip(),
        'localidad': (post_data.get('localidad') or '').strip(),
        'provincia': (post_data.get('provincia') or '').strip(),
        'pais': (post_data.get('pais') or '').strip(),
    }


def _render_form_cliente(request, accion, cliente=None, form_data=None):
    """Renderiza el formulario con valores iniciales resueltos y registros para validación en frontend."""
    data = form_data or {}
    user_actual = cliente.user if cliente else None
    campos = (
        'nombre', 'apellidos', 'dni', 'razon_social',
        'email', 'direccion', 'cp', 'localidad', 'provincia', 'pais',
    )

    inicial = {
        campo: data.get(campo) or (getattr(cliente, campo, '') or '') if cliente else (data.get(campo) or '')
        for campo in campos
    }
    inicial['username'] = data.get('username') or (user_actual.username if user_actual else '')

    return render(request, 'gestion/admin/clientes/add.html', {
        'accion': accion,
        'cliente': cliente,
        'form_data': data,
        'inicial': inicial,
        'clientes_registros': list(Cliente.objects.values('id', 'dni', 'email')),
    })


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
    
    super_usuario = request.user.is_superuser
    permisos = request.user.groups
    permisos = list(request.user.groups.values_list('name', flat=True))
    
    if not super_usuario and 'Clientes Finales' in permisos:
        total_clientes = 1 
        total_pedidos = Pedido.objects.filter(id_cliente=request.user).count()
        total_incidencias = Incidencia.objects.filter(id_cliente=request.user).count()
    else:    
        total_clientes = Cliente.objects.count()
        total_productos = Producto.objects.count()
        total_pedidos = Pedido.objects.count()
        total_incidencias = Incidencia.objects.count()
    
    return render(request, 'gestion/admin/dashboard.html', {
        'total_clientes': total_clientes,
        'total_productos': total_productos,
        'total_pedidos': total_pedidos,
        'total_incidencias': total_incidencias,
        'super_usuario': super_usuario,
        'permisos' : permisos
    })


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
@transaction.atomic
def usuarios_del(request, user_id):
    usuario = get_object_or_404(User, pk=user_id)
    
    if request.method == 'POST':
        try:
            usuario.delete()
            messages.success(request, 'Usuario eliminado correctamente.')
            return redirect('usuarios_list')
            
        except (RestrictedError, ProtectedError):
            transaction.set_rollback(True)
            messages.error(request, f"No se puede eliminar al usuario '{usuario.username}' porque tiene pedidos o registros asociados.")
            return redirect('usuarios_list')
            
        except Exception as e:
            transaction.set_rollback(True)
            messages.error(request, f"Hubo un error al eliminar el usuario: {e}")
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
        datos = _extraer_datos_post(request.POST)
        try:
            errores = _validar_datos_cliente(
                username=datos['username'],
                email=datos['email'],
                dni=datos['dni'],
            )
            if errores:
                for err in errores:
                    messages.error(request, err)
                return _render_form_cliente(request, 'Crear', cliente=None, form_data=datos)

            user = User.objects.create_user(
                username=datos['username'],
                email=datos['email'],
                password=datos['password'],
                first_name=datos['nombre'],
                last_name=datos['apellidos'],
            )

            grupo_clientes, _ = Group.objects.get_or_create(name='Clientes Finales')
            user.groups.add(grupo_clientes)

            Cliente.objects.create(
                user=user,
                dni=datos['dni'] or None,
                email=datos['email'],
                nombre=datos['nombre'],
                apellidos=datos['apellidos'],
                razon_social=datos['razon_social'],
                direccion=datos['direccion'],
                cp=datos['cp'],
                localidad=datos['localidad'],
                provincia=datos['provincia'],
                pais=datos['pais'],
            )

            messages.success(request, 'Cliente y usuario de acceso creados correctamente.')
            return redirect('clientes_list')

        except Exception as e:
            messages.error(request, f"Hubo un error y no se pudo guardar el registro: {e}")
            return _render_form_cliente(request, 'Crear', cliente=None, form_data=datos)

    return _render_form_cliente(request, 'Crear', cliente=None)


@login_required(login_url='/')
@transaction.atomic
def clientes_edit(request, user_id):
    cliente = get_object_or_404(Cliente, pk=user_id)

    if request.method == 'POST':
        datos = _extraer_datos_post(request.POST)
        try:
            errores = _validar_datos_cliente(
                username=datos['username'],
                email=datos['email'],
                dni=datos['dni'],
                cliente_actual=cliente,
            )
            if errores:
                for err in errores:
                    messages.error(request, err)
                return _render_form_cliente(request, 'Editar', cliente=cliente, form_data=datos)

            cliente.dni = datos['dni'] or None
            cliente.email = datos['email']
            cliente.nombre = datos['nombre']
            cliente.apellidos = datos['apellidos']
            cliente.razon_social = datos['razon_social']
            cliente.direccion = datos['direccion']
            cliente.cp = datos['cp']
            cliente.localidad = datos['localidad']
            cliente.provincia = datos['provincia']
            cliente.pais = datos['pais']
            cliente.save()

            if cliente.user:
                user = cliente.user
                user.username = datos['username']
                user.email = datos['email']
                user.first_name = datos['nombre']
                user.last_name = datos['apellidos']
                if datos['password']:
                    user.set_password(datos['password'])
                user.save()

            messages.success(request, 'Cliente modificado correctamente.')
            return redirect('clientes_edit', user_id=cliente.pk)

        except Exception as e:
            messages.error(request, f"Hubo un error y no se pudo guardar el registro: {e}")
            return _render_form_cliente(request, 'Editar', cliente=cliente, form_data=datos)

    return _render_form_cliente(request, 'Editar', cliente=cliente)

        
@login_required(login_url='/')
@transaction.atomic
def clientes_del(request, cliente_id):
    cliente = get_object_or_404(Cliente, pk=cliente_id)
    
    if request.method == 'POST':
        try:
            # Intentamos eliminar el cliente
            cliente.delete()
            messages.success(request, 'Cliente eliminado correctamente.')
            return redirect('clientes_list')
            
        except ProtectedError:
            # Error de protección por tener pedidos o incidencias asociadas
            transaction.set_rollback(True)
            messages.error(request, f"No se puede eliminar al cliente '{cliente.nombre} {cliente.apellidos}' porque tiene pedidos o incidencias asociadas.")
            return redirect('clientes_list')
            
        except Exception as e:
            transaction.set_rollback(True)
            messages.error(request, f"Hubo un error al eliminar el cliente: {e}")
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
def pedidos_add(request):
    clientes = Cliente.objects.all()
    productos = Producto.objects.all()

    if request.method == 'POST':
        token_raw = request.POST.get("token", "").strip()

        if not token_raw:
            messages.error(request, "Error al crear el pedido. Falta el token de envío.")
            return redirect('pedidos_list')

        try:
            token = str(uuid.UUID(token_raw))
        except ValueError:
            messages.error(request, "Error al crear el pedido. Token de envío no válido.")
            return redirect('pedidos_list')

        if Pedido.objects.filter(token=token).exists():
            messages.info(request, "Este pedido ya había sido registrado anteriormente.")
            return redirect('pedidos_list')

        try:
            id_cliente = request.POST.get('cliente')
            estado = int(request.POST.get('estado', '1'))
            cliente = get_object_or_404(Cliente, pk=id_cliente)

            productos_ids = request.POST.getlist('productos[]')
            cantidades = request.POST.getlist('cantidades[]')
            precios_unidad = request.POST.getlist('precios[]')

            total_pedido = Decimal('0.00')

            with transaction.atomic():
                if Pedido.objects.filter(token=token).exists():
                    messages.info(request, "Este pedido ya había sido registrado anteriormente.")
                    return redirect('pedidos_list')

                estado_raw = (request.POST.get('estado') or '1').strip()
                estado = MAPA_ESTADOS.get(estado_raw, 1)

                pedido = Pedido.objects.create(
                    token=token,
                    cliente=cliente,
                    estado=estado,
                    total=Decimal('0.00'),
                )

                for prod_id, cantidad, precio_modificado in zip(productos_ids, cantidades, precios_unidad):
                    cant = int(cantidad or 0)
                    if prod_id and cant > 0:
                        producto = Producto.objects.select_for_update().get(pk=prod_id)
                        stock_actual = producto.stock or 0

                        if stock_actual < cant:
                            raise ValueError(
                                f"Stock insuficiente para '{producto.nombre}' "
                                f"(disponible: {stock_actual}, solicitado: {cant})."
                            )

                        try:
                            precio_unit = (
                                Decimal(str(precio_modificado).strip().replace(',', '.'))
                                if precio_modificado not in (None, '')
                                else Decimal(str(producto.precio or 0))
                            )
                        except InvalidOperation:
                            precio_unit = Decimal(str(producto.precio or 0))

                        subtotal = precio_unit * cant
                        total_pedido += subtotal

                        PedidoProducto.objects.create(
                            pedido=pedido,
                            producto=producto,
                            cantidad=cant,
                            precio=precio_unit,
                        )

                        # Actualizo el stock del producto
                        Producto.objects.filter(pk=producto.pk).update(
                            stock=F('stock') - cant
                        )

                pedido.total = total_pedido
                pedido.save(update_fields=['total'])

            messages.success(request, 'Pedido creado correctamente.')
            return redirect('pedidos_list')

        except IntegrityError:
            messages.info(request, "Este pedido ya había sido registrado anteriormente.")
            return redirect('pedidos_list')

        except Exception as e:
            messages.error(request, f"Error al crear el pedido: {e}")
            return render(request, 'gestion/admin/pedidos/add.html', {
                'accion': 'Crear',
                'token': token,
                'clientes': clientes,
                'productos': productos,
            })

    return render(request, 'gestion/admin/pedidos/add.html', {
        'accion': 'Crear',
        'token': str(uuid.uuid4()),
        'clientes': clientes,
        'productos': productos,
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
    

@login_required(login_url='/')
def incidencias_list(request):
    incidencias = Incidencia.objects.all().order_by('-id')
    return render(request, 'gestion/admin/incidencias/list.html', {
        'incidencias': incidencias
    })

@login_required(login_url='/')
@transaction.atomic
def incidencias_add(request):
    clientes = Cliente.objects.all()
    # solo los usuarios que pertenezcan al grupo 'Técnicos'
    tecnicos = User.objects.filter(groups__name='Técnicos')

    if request.method == 'POST':
        try:
            id_cliente = request.POST.get('cliente')
            id_tecnico = request.POST.get('tecnico')
            descripcion = request.POST.get('descripcion')
            estado = int(request.POST.get('estado', 1))
            solucion = request.POST.get('solucion', '')

            cliente_obj = get_object_or_404(Cliente, pk=id_cliente)
            tecnico_obj = User.objects.get(pk=id_tecnico) if id_tecnico else None

            fecha_cierre = timezone.now() if estado == 3 else None

            Incidencia.objects.create(
                cliente=cliente_obj,
                tecnico=tecnico_obj,
                descripcion=descripcion,
                estado=estado,
                solucion=solucion if estado == 3 else None,
                fecha_cierre=fecha_cierre
            )

            messages.success(request, 'Incidencia creada correctamente.')
            return redirect('incidencias_list')

        except Exception as e:
            transaction.set_rollback(True)
            messages.error(request, f"Error al crear la incidencia: {e}")

    return render(request, 'gestion/admin/incidencias/add.html', {
        'accion': 'Crear',
        'clientes': clientes,
        'tecnicos': tecnicos
    })

@login_required(login_url='/')
@transaction.atomic
def incidencias_edit(request, incidencia_id):
    incidencia = get_object_or_404(Incidencia, pk=incidencia_id)
    clientes = Cliente.objects.all()
    tecnicos = User.objects.filter(groups__name='tecnicos')

    if request.method == 'POST':
        try:
            id_cliente = request.POST.get('cliente')
            id_tecnico = request.POST.get('tecnico')
            descripcion = request.POST.get('descripcion')
            estado = int(request.POST.get('estado', 1))
            solucion = request.POST.get('solucion', '')

            incidencia.cliente = get_object_or_404(Cliente, pk=id_cliente)
            incidencia.tecnico = User.objects.get(pk=id_tecnico) if id_tecnico else None
            incidencia.descripcion = descripcion
            incidencia.estado = estado
            incidencia.solucion = solucion if estado == 3 else None

            # Si pasa a cerrado (3) y no tenía fecha de cierre, se la asignamos
            if estado == 3 and not incidencia.fecha_cierre:
                incidencia.fecha_cierre = timezone.now()
            elif estado != 3:
                incidencia.fecha_cierre = None

            incidencia.save()

            messages.success(request, 'Incidencia modificada correctamente.')
            return redirect('incidencias_list')

        except Exception as e:
            transaction.set_rollback(True)
            messages.error(request, f"Error al actualizar la incidencia: {e}")

    return render(request, 'gestion/admin/incidencias/add.html', {
        'accion': 'Editar',
        'incidencia': incidencia,
        'clientes': clientes,
        'tecnicos': tecnicos
    })

@login_required(login_url='/')
@transaction.atomic
def incidencias_reabrir(request, incidencia_id):
    """Crea una nueva incidencia con padre asignado a partir de una cerrada"""
    incidencia_original = get_object_or_404(Incidencia, pk=incidencia_id)
    
    if request.method == 'POST':
        try:
            descripcion_reapertura = request.POST.get('descripcion')
            id_tecnico = request.POST.get('tecnico')
            tecnico_obj = User.objects.get(pk=id_tecnico) if id_tecnico else incidencia_original.tecnico

            Incidencia.objects.create(
                incidencia_padre=incidencia_original,
                cliente=incidencia_original.cliente,
                tecnico=tecnico_obj,
                descripcion=descripcion_reapertura,
                estado=1  # Pendiente
            )

            messages.success(request, f'Incidencia #{incidencia_original.id} reabierta correctamente (Nueva incidencia generada).')
            return redirect('incidencias_list')

        except Exception as e:
            transaction.set_rollback(True)
            messages.error(request, f"Error al reabrir la incidencia: {e}")

    tecnicos = User.objects.filter(groups__name='Técnicos')
    
    return render(request, 'gestion/admin/incidencias/reabrir.html', {
        'incidencia': incidencia_original,
        'tecnicos': tecnicos
    })

@login_required(login_url='/')
@transaction.atomic
def incidencias_del(request, incidencia_id):
    incidencia = get_object_or_404(Incidencia, pk=incidencia_id)
    
    if request.method == 'POST':
        try:
            incidencia.delete()
            messages.success(request, 'Incidencia eliminada correctamente.')
            return redirect('incidencias_list')
        except Exception as e:
            transaction.set_rollback(True)
            messages.error(request, f"Hubo un error al eliminar la incidencia: {e}")
            return redirect('incidencias_list')
        
    return render(request, 'gestion/admin/incidencias/del.html', {
        'incidencia': incidencia
    })