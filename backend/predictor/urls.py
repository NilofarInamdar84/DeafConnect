
from django.urls import path
from .views import predict_sign, isl_categories

urlpatterns = [
    path("predict/", predict_sign, name="predict_sign"),
    path("isl/categories/", isl_categories, name="isl_categories"),
]

from django.urls import path
from .views import predict_sign, isl_categories, isl_phrases

urlpatterns = [
    path("predict/", predict_sign, name="predict_sign"),
    path("isl/categories/", isl_categories, name="isl_categories"),
    path("isl/phrases/", isl_phrases, name="isl_phrases"),
]

