import json
from unittest.mock import patch

from django.db.utils import OperationalError
from django.urls import reverse
from rest_framework.test import APITestCase
from .models import User


class TestUserView(APITestCase):
    def setUp(self):
        user = User(name='Test1', dni='09876543210')
        user.save()
        self.url = reverse("users-list")
        self.data = {'name': 'Test2', 'dni': '09876543211'}

    def test_post(self):
        response = self.client.post(self.url, self.data, format='json')
        self.assertEqual(response.status_code, 201)
        self.assertEqual(
            json.loads(response.content),
            {"id": 2, "name": "Test2", "dni": "09876543211"},
        )
        self.assertEqual(User.objects.count(), 2)

    def test_get_list(self):
        response = self.client.get(self.url)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(len(json.loads(response.content)), 1)

    def test_get(self):
        response = self.client.get(f"{self.url}1/")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(
            json.loads(response.content),
            {"id": 1, "name": "Test1", "dni": "09876543210"},
        )

    def test_duplicate_is_rejected(self):
        response = self.client.post(self.url, {'name': 'Again', 'dni': '09876543210'}, format='json')
        self.assertEqual(response.status_code, 400)
        self.assertEqual(User.objects.count(), 1)

    def test_unknown_user(self):
        self.assertEqual(self.client.get(f"{self.url}999/").status_code, 404)


class TestHealth(APITestCase):
    def test_live_and_ready(self):
        self.assertEqual(self.client.get('/healthz').status_code, 200)
        self.assertEqual(self.client.get('/readyz').status_code, 200)

    def test_not_ready_without_database_but_still_live(self):
        with patch('demo.health.connection.cursor', side_effect=OperationalError):
            self.assertEqual(self.client.get('/readyz').status_code, 503)
            self.assertEqual(self.client.get('/healthz').status_code, 200)
