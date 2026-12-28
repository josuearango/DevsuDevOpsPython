from django.db import connection
from django.http import JsonResponse


def live(request):
    """The process answers. It does not touch the database, so a database outage never restarts the pods."""
    return JsonResponse({'status': 'ok'})


def ready(request):
    """The pod can serve traffic: its database answers."""
    try:
        with connection.cursor() as cursor:
            cursor.execute('SELECT 1')
    except Exception:
        return JsonResponse({'status': 'database unavailable'}, status=503)
    return JsonResponse({'status': 'ok'})
