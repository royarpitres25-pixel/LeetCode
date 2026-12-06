from django.urls import path
from .views import add_numbers

urlpatterns = [
    path("add-numbers/", add_numbers),
]