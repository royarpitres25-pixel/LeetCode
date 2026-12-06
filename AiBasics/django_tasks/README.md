# Building a Django Application (Tasks App)

A step-by-step guide to building a Django app, using this `django_tasks` project as the example. The project package is `config/` and the app we build is `tasks` (a simple to-do list).

---

## 1. Prerequisites

- Python 3.12+ (`python3 --version`)
- A terminal open in the project folder (`django_tasks/`)

## 2. Set up a virtual environment

```bash
python3 -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install django
pip freeze > requirements.txt
```

Check that it installed: `python -m django --version`

## 3. Create the project

> Already done in this repo: `config/` and `manage.py` exist.

```bash
django-admin startproject config .
```

The trailing `.` creates the project in the current folder instead of nesting another directory.

| File | Purpose |
|------|---------|
| `manage.py` | Command-line entry point (runserver, migrate, etc.) |
| `config/settings.py` | Project configuration (apps, database, templates) |
| `config/urls.py` | Root URL routing |
| `config/wsgi.py` / `asgi.py` | Entry points for production servers |

Run it to confirm it works:

```bash
python manage.py migrate
python manage.py runserver
```

Open http://127.0.0.1:8000/ and you should see the Django welcome page.

## 4. Create an app

A **project** is the whole site. An **app** is one feature inside it.

```bash
python manage.py startapp tasks
```

Register it in [config/settings.py](config/settings.py):

```python
INSTALLED_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    'tasks',   # <-- add this
]
```

## 5. Define a model

`tasks/models.py`:

```python
from django.db import models


class Task(models.Model):
    title = models.CharField(max_length=200)
    description = models.TextField(blank=True)
    completed = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['completed', '-created_at']

    def __str__(self):
        return self.title
```

Create and apply the migration:

```bash
python manage.py makemigrations tasks
python manage.py migrate
```

> Run `makemigrations` and then `migrate` every time you change a model.

## 6. Register the model in the admin

`tasks/admin.py`:

```python
from django.contrib import admin
from .models import Task


@admin.register(Task)
class TaskAdmin(admin.ModelAdmin):
    list_display = ('title', 'completed', 'created_at')
    list_filter = ('completed',)
    search_fields = ('title',)
```

Create an admin user, then sign in at http://127.0.0.1:8000/admin/:

```bash
python manage.py createsuperuser
```

## 7. Create a form

`tasks/forms.py` (new file):

```python
from django import forms
from .models import Task


class TaskForm(forms.ModelForm):
    class Meta:
        model = Task
        fields = ['title', 'description', 'completed']
```

## 8. Write views

`tasks/views.py`:

```python
from django.shortcuts import render, redirect, get_object_or_404
from .models import Task
from .forms import TaskForm


def task_list(request):
    tasks = Task.objects.all()
    return render(request, 'tasks/task_list.html', {'tasks': tasks})


def task_create(request):
    form = TaskForm(request.POST or None)
    if form.is_valid():
        form.save()
        return redirect('tasks:list')
    return render(request, 'tasks/task_form.html', {'form': form})


def task_update(request, pk):
    task = get_object_or_404(Task, pk=pk)
    form = TaskForm(request.POST or None, instance=task)
    if form.is_valid():
        form.save()
        return redirect('tasks:list')
    return render(request, 'tasks/task_form.html', {'form': form})


def task_delete(request, pk):
    task = get_object_or_404(Task, pk=pk)
    if request.method == 'POST':
        task.delete()
        return redirect('tasks:list')
    return render(request, 'tasks/task_confirm_delete.html', {'task': task})
```

## 9. Wire up URLs

`tasks/urls.py` (new file):

```python
from django.urls import path
from . import views

app_name = 'tasks'

urlpatterns = [
    path('', views.task_list, name='list'),
    path('new/', views.task_create, name='create'),
    path('<int:pk>/edit/', views.task_update, name='update'),
    path('<int:pk>/delete/', views.task_delete, name='delete'),
]
```

Include them in [config/urls.py](config/urls.py):

```python
from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path('admin/', admin.site.urls),
    path('', include('tasks.urls')),
]
```

## 10. Add templates

Django finds templates in `<app>/templates/` because `APP_DIRS` is `True` in settings. Create this structure:

```
tasks/
└── templates/
    └── tasks/
        ├── base.html
        ├── task_list.html
        ├── task_form.html
        └── task_confirm_delete.html
```

The inner `tasks/` folder namespaces the templates so they don't clash with other apps.

**`base.html`**

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>{% block title %}Tasks{% endblock %}</title>
</head>
<body>
  <h1><a href="{% url 'tasks:list' %}">Tasks</a></h1>
  {% block content %}{% endblock %}
</body>
</html>
```

**`task_list.html`**

```html
{% extends 'tasks/base.html' %}
{% block content %}
  <a href="{% url 'tasks:create' %}">+ New task</a>
  <ul>
    {% for task in tasks %}
      <li>
        {% if task.completed %}<s>{{ task.title }}</s>{% else %}{{ task.title }}{% endif %}
        — <a href="{% url 'tasks:update' task.pk %}">Edit</a>
        | <a href="{% url 'tasks:delete' task.pk %}">Delete</a>
      </li>
    {% empty %}
      <li>No tasks yet.</li>
    {% endfor %}
  </ul>
{% endblock %}
```

**`task_form.html`**

```html
{% extends 'tasks/base.html' %}
{% block content %}
  <form method="post">
    {% csrf_token %}
    {{ form.as_p }}
    <button type="submit">Save</button>
  </form>
{% endblock %}
```

**`task_confirm_delete.html`**

```html
{% extends 'tasks/base.html' %}
{% block content %}
  <p>Delete "{{ task.title }}"?</p>
  <form method="post">
    {% csrf_token %}
    <button type="submit">Yes, delete</button>
    <a href="{% url 'tasks:list' %}">Cancel</a>
  </form>
{% endblock %}
```

> Every `POST` form needs `{% csrf_token %}`. Without it, Django rejects the request with a 403 error.

## 11. Run it

```bash
python manage.py runserver
```

- App: http://127.0.0.1:8000/
- Admin: http://127.0.0.1:8000/admin/

## 12. Write tests

`tasks/tests.py`:

```python
from django.test import TestCase
from django.urls import reverse
from .models import Task


class TaskTests(TestCase):
    def test_list_page_loads(self):
        response = self.client.get(reverse('tasks:list'))
        self.assertEqual(response.status_code, 200)

    def test_create_task(self):
        self.client.post(reverse('tasks:create'), {'title': 'Buy milk'})
        self.assertTrue(Task.objects.filter(title='Buy milk').exists())

    def test_delete_task(self):
        task = Task.objects.create(title='Temp')
        self.client.post(reverse('tasks:delete', args=[task.pk]))
        self.assertFalse(Task.objects.filter(pk=task.pk).exists())
```

```bash
python manage.py test
```

---

## How a request flows

```
Browser → config/urls.py → tasks/urls.py → view → model (database)
                                              ↓
Browser ←──────────── HTML response ←──── template
```

## Common commands

| Command | What it does |
|---------|--------------|
| `python manage.py runserver` | Start the development server |
| `python manage.py startapp <name>` | Create a new app |
| `python manage.py makemigrations` | Generate migrations from model changes |
| `python manage.py migrate` | Apply migrations to the database |
| `python manage.py createsuperuser` | Create an admin login |
| `python manage.py shell` | Python shell with Django loaded |
| `python manage.py test` | Run the tests |

## Before deploying to production

- Move `SECRET_KEY` out of `settings.py` into an environment variable.
- Set `DEBUG = False` and fill in `ALLOWED_HOSTS`.
- Switch from SQLite to PostgreSQL for real traffic.
- Run `python manage.py collectstatic` and serve static files (for example with WhiteNoise).
- Serve the app with Gunicorn or Uvicorn, not `runserver`.
- Run `python manage.py check --deploy` to list remaining security issues.

## Next steps

- Add user accounts (`django.contrib.auth`) so each user sees only their own tasks.
- Rewrite the views as class-based views (`ListView`, `CreateView`, and so on).
- Build a JSON API with Django REST Framework.
- Official tutorial: https://docs.djangoproject.com/en/stable/intro/tutorial01/
