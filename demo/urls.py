from django.conf import settings
from django.contrib import admin
from django.urls import include, path

from . import health

urlpatterns = [
    path('api/', include('api.urls')),
    path('healthz', health.live),
    path('readyz', health.ready),
]

if settings.DEBUG:
    urlpatterns.append(path('admin/', admin.site.urls))
