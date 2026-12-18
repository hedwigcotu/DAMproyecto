from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth.decorators import login_required
from django.contrib.auth import authenticate, login, logout
from django.db import IntegrityError, transaction
from django.contrib.auth.models import User, Permission, Group
from django.contrib import messages
from django.core.files.storage import FileSystemStorage
from django.conf import settings
from django.utils import timezone
from django.db.models import F
from django.db.models.deletion import ProtectedError, RestrictedError
from functools import wraps
import os
import uuid
from decimal import Decimal, InvalidOperation

from .models import Cliente, Producto, Pedido, Incidencia, PedidoProducto


def requiere_grupos(*grupos_permitidos):
    """
    Decorador para restringir el acceso a vistas según el grupo RBAC del usuario.
    El superusuario (Dirección) siempre tiene acceso total.
    """
    def decorator(view_func):
        @wraps(view_func)
        def _wrapped_view(request, *args, **kwargs):
            if not request.user.is_authenticated:
                return redirect('login')
            
            # El superusuario o perfil de Dirección tiene acceso global
            if request.user.is_superuser:
                return view_func(request, *args, **kwargs)
            
            # Comprobación de grupos asignados al usuario
            user_grupos = set(request.user.groups.values_list('name', flat=True))
            if any(g in user_grupos for g in grupos_permitidos):
                return view_func(request, *args, **kwargs)
            
            # Redirección segura si intenta forzar la URL sin permisos
            messages.error(request, "No tienes permisos suficientes para acceder a esta funcionalidad.")
            return redirect('dashboard')
        return _wrapped_view
    return decorator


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
    """Renderiza el formulario con valores iniciales resueltos."""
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

def logout_view(request):
    logout(request)
    return redirect('login')

@login_required(login_url='/')
def dashboard_view(request):
    super_usuario = request.user.is_superuser
    grupos_usuario = set(request.user.groups.values_list('name', flat=True))
    permisos = list(grupos_usuario)

    es_admin_global = super_usuario or ('Dirección' in grupos_usuario)
    es_cliente_final = (not es_admin_global) and ('Clientes Finales' in grupos_usuario)

    puede_ver_clientes = es_admin_global or bool(
        grupos_usuario & {'Administración', 'Comercial', 'Soporte', 'Clientes Finales'}
    )
    puede_ver_productos = es_admin_global or bool(
        grupos_usuario & {'Almacén', 'Comercial', 'Administración', 'Clientes Finales'}
    )
    puede_ver_pedidos = es_admin_global or bool(
        grupos_usuario & {'Comercial', 'Almacén', 'Soporte', 'Administración', 'Clientes Finales'}
    )

    if es_cliente_final:
        total_clientes = Cliente.objects.filter(user=request.user).count() if puede_ver_clientes else 0
        productos_qs = Producto.objects.order_by('nombre') if puede_ver_productos else Producto.objects.none()
        pedidos_qs = (
            Pedido.objects.select_related('cliente')
            .filter(cliente__user=request.user)
            .order_by('-id')
            if puede_ver_pedidos else Pedido.objects.none()
        )
    else:
        total_clientes = Cliente.objects.count() if puede_ver_clientes else 0
        productos_qs = Producto.objects.order_by('-id') if puede_ver_productos else Producto.objects.none()
        pedidos_qs = Pedido.objects.select_related('cliente').order_by('-id') if puede_ver_pedidos else Pedido.objects.none()

    total_productos = productos_qs.count() if puede_ver_productos else 0
    total_pedidos = pedidos_qs.count() if puede_ver_pedidos else 0

    return render(request, 'gestion/admin/dashboard.html', {
        'total_clientes': total_clientes,
        'total_productos': total_productos,
        'total_pedidos': total_pedidos,
        'super_usuario': super_usuario,
        'permisos': permisos,
        'es_cliente_final': es_cliente_final,
        'puede_ver_clientes': puede_ver_clientes,
        'puede_ver_productos': puede_ver_productos,
        'puede_ver_pedidos': puede_ver_pedidos,
        'productos_dashboard': productos_qs[:10] if puede_ver_productos else [],
        'pedidos_dashboard': pedidos_qs[:10] if puede_ver_pedidos else [],
    })

@login_required(login_url='/')
@requiere_grupos('Dirección')
def usuarios_list(request):
    usuarios = User.objects.all().prefetch_related('groups')
    return render(request, 'gestion/admin/usuarios/list.html', {
        'usuarios': usuarios, 
        'accion': 'Listado'
    })


@login_required(login_url='/')
@requiere_grupos('Dirección')
def usuarios_add(request):
    permisos = Permission.objects.all()
    grupos = Group.objects.all()
    grupo_clientes = Group.objects.filter(name='Clientes Finales').first()
    inicial = {'username': '', 'email': ''}
    grupos_seleccionados = set()

    if request.method == 'POST':
        username = (request.POST.get('username') or '').strip()
        email = (request.POST.get('email') or '').strip()
        password = request.POST.get('password')
        permisos_seleccionados = request.POST.getlist('permissions')
        grupos_seleccionados = {str(gid) for gid in request.POST.getlist('groups')}
        inicial = {'username': username, 'email': email}

        if grupo_clientes:
            grupos_seleccionados.discard(str(grupo_clientes.id))

        if not username:
            messages.error(request, 'El nombre de usuario es obligatorio.')
        elif User.objects.filter(username=username).exists():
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
        'inicial': inicial,
        'permisos': permisos,
        'grupos': grupos,
        'es_cliente_final': False,
        'grupos_seleccionados': grupos_seleccionados,
    })



@login_required(login_url='/')
@requiere_grupos('Dirección')
def usuarios_edit(request, user_id):
    usuario = get_object_or_404(User, pk=user_id)
    permisos = Permission.objects.all()
    grupos = Group.objects.all()
    grupo_clientes = Group.objects.filter(name='Clientes Finales').first()
    es_cliente_final = usuario.groups.filter(name='Clientes Finales').exists()
    inicial = {
        'username': usuario.username,
        'email': usuario.email,
    }

    if request.method == 'POST':
        username = (request.POST.get('username') or '').strip()
        email = (request.POST.get('email') or '').strip()
        password = request.POST.get('password')
        permisos_seleccionados = request.POST.getlist('permissions')
        inicial = {'username': username, 'email': email}

        if not username:
            messages.error(request, 'El nombre de usuario es obligatorio.')
        elif User.objects.filter(username=username).exclude(pk=usuario.pk).exists():
            messages.error(request, 'Ese nombre de usuario ya está en uso.')
        else:
            usuario.username = username
            usuario.email = email
            if password:
                usuario.set_password(password)
            usuario.save()

            usuario.user_permissions.set(permisos_seleccionados)

            if es_cliente_final:
                grupos_finales = list(usuario.groups.values_list('id', flat=True))
            else:
                grupos_post = {str(gid) for gid in request.POST.getlist('groups')}
                if grupo_clientes:
                    grupos_post.discard(str(grupo_clientes.id))
                grupos_finales = list(grupos_post)

            usuario.groups.set(grupos_finales)

            messages.success(request, 'Usuario actualizado correctamente.')
            return redirect('usuarios_list')

    return render(request, 'gestion/admin/usuarios/add.html', {
        'accion': 'Editar',
        'usuario': usuario,
        'inicial': inicial,
        'permisos': permisos,
        'grupos': grupos,
        'es_cliente_final': es_cliente_final,
    })


@login_required(login_url='/')
@requiere_grupos('Dirección')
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
            messages.error(request, f"No se puede eliminar al usuario '{usuario.username}' porque tiene registros asociados.")
            return redirect('usuarios_list')
        except Exception as e:
            transaction.set_rollback(True)
            messages.error(request, f"Hubo un error al eliminar el usuario: {e}")
            return redirect('usuarios_list')
            
    return render(request, 'gestion/admin/usuarios/del.html', {'usuario': usuario})


@login_required(login_url='/')
@requiere_grupos('Administración', 'Comercial', 'Soporte', 'Dirección', 'Clientes Finales')
def clientes_list(request):
    clientes = Cliente.objects.all()
    return render(request, 'gestion/admin/clientes/list.html', {
        'clientes': clientes,
        'accion': 'Listado'
    })


@login_required(login_url='/')
@requiere_grupos('Administración', 'Comercial', 'Dirección')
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
@requiere_grupos('Administración', 'Comercial', 'Dirección')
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
@requiere_grupos('Administración', 'Dirección')
@transaction.atomic
def clientes_del(request, cliente_id):
    cliente = get_object_or_404(Cliente, pk=cliente_id)
    if request.method == 'POST':
        try:
            cliente.delete()
            messages.success(request, 'Cliente eliminado correctamente.')
            return redirect('clientes_list')
        except ProtectedError:
            transaction.set_rollback(True)
            messages.error(request, f"No se puede eliminar al cliente '{cliente.nombre} {cliente.apellidos}' porque tiene pedidos o incidencias asociadas.")
            return redirect('clientes_list')
        except Exception as e:
            transaction.set_rollback(True)
            messages.error(request, f"Hubo un error al eliminar el cliente: {e}")
            return redirect('clientes_list')
        
    return render(request, 'gestion/admin/clientes/del.html', {'cliente': cliente})


@login_required(login_url='/')
@requiere_grupos('Almacén', 'Comercial', 'Administración', 'Dirección')
def productos_list(request):
    productos = Producto.objects.all().order_by('-id')
    return render(request, 'gestion/admin/productos/list.html', {
        'productos': productos,
        'accion': 'Listado'
    })


@login_required(login_url='/')
@requiere_grupos('Almacén', 'Dirección')
@transaction.atomic
def productos_add(request):
    inicial = {
        'nombre': '',
        'descripcion': '',
        'precio': '',
        'stock': '',
    }

    if request.method == 'POST':
        nombre = (request.POST.get('nombre') or '').strip()
        descripcion = (request.POST.get('descripcion') or '').strip()
        precio = request.POST.get('precio') or ''
        stock = request.POST.get('stock') or ''
        inicial = {
            'nombre': nombre,
            'descripcion': descripcion,
            'precio': precio,
            'stock': stock,
        }

        try:
            if not nombre:
                messages.error(request, 'El nombre del producto es obligatorio.')
            elif Producto.objects.filter(nombre=nombre).exists():
                messages.error(request, f"El producto '{nombre}' ya existe.")
            else:
                img_ruta = ''
                if 'img' in request.FILES:
                    img_file = request.FILES['img']
                    fs = FileSystemStorage(location=os.path.join(settings.MEDIA_ROOT, 'productos'))
                    filename = fs.save(img_file.name, img_file)
                    img_ruta = f"productos/{filename}"

                Producto.objects.create(
                    nombre=nombre,
                    descripcion=descripcion,
                    img=img_ruta,
                    precio=precio,
                    stock=stock,
                )

                messages.success(request, 'Producto creado correctamente.')
                return redirect('productos_list')

        except Exception as e:
            messages.error(request, f"Error al crear el producto: {e}")

    return render(request, 'gestion/admin/productos/add.html', {
        'accion': 'Crear',
        'producto': None,
        'inicial': inicial,
    })


@login_required(login_url='/')
@requiere_grupos('Almacén', 'Dirección')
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

    return render(request, 'gestion/admin/productos/add.html', {'accion': 'Editar', 'producto': producto})


@login_required(login_url='/')
@requiere_grupos('Almacén', 'Dirección')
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
        
    return render(request, 'gestion/admin/productos/del.html', {'producto': producto})


@login_required(login_url='/')
@requiere_grupos('Comercial', 'Almacén', 'Soporte', 'Administración', 'Clientes Finales', 'Dirección')
def pedidos_list(request):
    pedidos = Pedido.objects.select_related('cliente').all().order_by('-id')
    return render(request, 'gestion/admin/pedidos/list.html', {
        'pedidos': pedidos,
        'accion': 'Listado'
    })


@login_required(login_url='/')
@requiere_grupos('Comercial', 'Dirección')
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

        # Verificación de idempotencia (Evita duplicidad por parpadeo de cobertura móvil INC-01)
        if Pedido.objects.filter(token=token).exists():
            messages.info(request, "Este pedido ya había sido registrado anteriormente.")
            return redirect('pedidos_list')

        try:
            id_cliente = request.POST.get('cliente')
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

                        # Actualización de stock en tiempo real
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
@requiere_grupos('Comercial', 'Dirección')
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

            pedido.cliente = cliente
            pedido.estado = estado
            pedido.save()

            pedido.detalles.all().delete()

            productos_ids = request.POST.getlist('productos[]')
            cantidades = request.POST.getlist('cantidades[]')
            precios_unidad = request.POST.getlist('precios[]')

            total_pedido = Decimal('0.00')

            for prod_id, cantidad, precio_modificado in zip(productos_ids, cantidades, precios_unidad):
                cant = int(cantidad or 0)
                if prod_id and cant > 0:
                    producto = Producto.objects.get(pk=prod_id)
                    precio_unit = Decimal(str(precio_modificado)) if precio_modificado else Decimal(str(producto.precio))
                    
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
@requiere_grupos('Administración', 'Dirección')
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
        
    return render(request, 'gestion/admin/pedidos/del.html', {'pedido': pedido})


@login_required(login_url='/')
@requiere_grupos('Soporte', 'Administración', 'Clientes Finales', 'Dirección')
def incidencias_list(request):
    incidencias = Incidencia.objects.all().order_by('-id')
    return render(request, 'gestion/admin/incidencias/list.html', {
        'incidencias': incidencias
    })


@login_required(login_url='/')
@requiere_grupos('Soporte', 'Administración', 'Dirección')
@transaction.atomic
def incidencias_add(request):
    clientes = Cliente.objects.all()
    tecnicos = User.objects.filter(groups__name__in=['Soporte', 'Técnicos'])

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
@requiere_grupos('Soporte', 'Administración', 'Dirección')
@transaction.atomic
def incidencias_edit(request, incidencia_id):
    incidencia = get_object_or_404(Incidencia, pk=incidencia_id)
    clientes = Cliente.objects.all()
    tecnicos = User.objects.filter(groups__name__in=['Soporte', 'Técnicos'])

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
@requiere_grupos('Soporte', 'Administración', 'Dirección')
@transaction.atomic
def incidencias_reabrir(request, incidencia_id):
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
                estado=1
            )

            messages.success(request, f'Incidencia #{incidencia_original.id} reabierta correctamente.')
            return redirect('incidencias_list')

        except Exception as e:
            transaction.set_rollback(True)
            messages.error(request, f"Error al reabrir la incidencia: {e}")

    tecnicos = User.objects.filter(groups__name__in=['Soporte', 'Técnicos'])
    
    return render(request, 'gestion/admin/incidencias/reabrir.html', {
        'incidencia': incidencia_original,
        'tecnicos': tecnicos
    })


@login_required(login_url='/')
@requiere_grupos('Soporte', 'Dirección')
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
        
    return render(request, 'gestion/admin/incidencias/del.html', {'incidencia': incidencia})
