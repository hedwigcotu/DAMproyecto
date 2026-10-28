from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth.decorators import login_required
from django.contrib.auth import authenticate, login
from django.contrib.auth.models import User, Permission, Group
from django.contrib import messages

from .models import Cliente, Producto, Pedido, Incidencia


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
