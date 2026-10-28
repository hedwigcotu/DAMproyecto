"""
URL configuration for proyecto project.

The `urlpatterns` list routes URLs to views. For more information please see:
    https://docs.djangoproject.com/en/6.1/topics/http/urls/
Examples:
Function views
    1. Add an import:  from my_app import views
    2. Add a URL to urlpatterns:  path('', views.home, name='home')
Class-based views
    1. Add an import:  from other_app.views import Home
    2. Add a URL to urlpatterns:  path('', Home.as_view(), name='home')
Including another URLconf
    1. Import the include() function: from django.urls import include, path
    2. Add a URL to urlpatterns:  path('blog/', include('blog.urls'))
"""
from django.contrib import admin
from django.urls import path
from gestion.views import (
    login_view, dashboard_view, 
    usuarios_list, usuarios_add, usuarios_edit, usuarios_del,
    clientes_add, clientes_edit, clientes_list, clientes_del,
    productos_add, productos_edit, productos_list, productos_del
)

urlpatterns = [
    #path('admin/', admin.site.urls),
    path('', login_view, name='login'),
    path('dashboard/', dashboard_view, name='dashboard'),
    
    # Rutas para la gestión de usuarios
    path('usuarios/', usuarios_list, name='usuarios_list'),
    path('usuarios/crear/', usuarios_add, name='usuarios_add'),
    path('usuarios/editar/<int:user_id>/', usuarios_edit, name='usuarios_edit'),
    path('usuarios/borrar/<int:user_id>/', usuarios_del, name='usuarios_del'),
    
    # Rutas para la gestión de clientes
    path('clientes/', clientes_list, name='clientes_list'),
    path('clientes/crear/', clientes_add, name='clientes_add'),
    path('clientes/editar/<int:user_id>/', clientes_edit, name='clientes_edit'),
    path('clientes/borrar/<int:user_id>/', clientes_del, name='clientes_del'),
  
    # Rutas para la gestión de productos
    path('productos/', productos_list, name='productos_list'),
    path('productos/crear/', productos_add, name='productos_add'),
    path('productos/editar/<int:user_id>/', productos_edit, name='productos_edit'),
    path('productos/borrar/<int:user_id>/', productos_del, name='productos_del'),
]
