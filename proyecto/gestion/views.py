from django.shortcuts import render, redirect
from django.contrib.auth.decorators import login_required
from django.contrib.auth import authenticate, login

from .models import Cliente, Producto, Pedido, Incidencia, Usuario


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
        'total_usuarios': Usuario.objects.count(),
        'total_clientes': Cliente.objects.count(),
        'total_productos': Producto.objects.count(),
        'total_pedidos': Pedido.objects.count(),
        'total_incidencias': Incidencia.objects.count(),
    }
    return render(request, 'gestion/admin/dashboard.html', context)

