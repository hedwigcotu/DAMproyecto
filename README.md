# SoftWorld Solutions S.L. — Vertical Slice (Django + MySQL)

Este repositorio contiene la demostración técnica ejecutable (**Vertical Slice**) del sistema unificado de gestión de clientes, pedidos, productos e incidencias para **SoftWorld Solutions S.L.**, correspondiente a la UT4/UT5 del proyecto DAM.

---

## Stack Tecnológico

* **Backend:** Django 6.1.2 (Python)
* **Base de datos:** MySQL 8.0+ / MariaDB 10.5+
* **Frontend:** Vue 3 (CDN), Tailwind CSS (estética *Zinc*), Material Symbols
* **Control de acceso:** RBAC basado en grupos de Django (`requiere_grupos`)

---

## Requisitos Previos

* **Python 3.10+** (recomendado 3.12)
* **MySQL 8.0+** o **MariaDB 10.5+**
* **Git**

---

## Puesta en Marcha Rápida (3 Pasos)

### 1. Clonar el repositorio y preparar el entorno virtual

```bash
git clone https://github.com/hedwigcotu/DAMproyecto
cd DAMproyecto
python -m venv venv

# En Linux/macOS:
source venv/bin/activate

# En Windows:
venv\Scripts\activate

pip install -r requirements.txt
```

### 2. Configuración de base de datos, volcado inicial y migraciones

En `proyecto/proyecto/settings.py` configura `DATABASES`:

```python
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.mysql',
        'NAME': 'salome_dbproyecto',
        'USER': 'usuario_db',
        'PASSWORD': 'password',
        'HOST': 'localhost',
        'PORT': '3306',
    }
}
```

```bash
mysql -u usuario_db -p salome_dbproyecto < salome_dbproyecto.sql

cd proyecto
python manage.py migrate
python manage.py createsuperuser
```

### 3. Arranque y prueba en local

```bash
python manage.py runserver
```

Abre el navegador en [http://127.0.0.1:8000/](http://127.0.0.1:8000/).

### Estructura del Proyecto

```text
DAMproyecto/
├── requirements.txt
├── salome_dbproyecto.sql   # SQL DB
├── venv/                   # No subir a Git
└── proyecto/
    ├── manage.py
    ├── media/              # Imágenes subidas
    ├── gestion/            # Modelos, vistas, decoradores RBAC y templates
    └── proyecto/           # settings.py, urls.py, wsgi.py
```
