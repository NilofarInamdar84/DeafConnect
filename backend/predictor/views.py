import joblib
import numpy as np

from pathlib import Path
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
import json


# Load the trained model once when Django starts
MODEL_PATH = Path(__file__).resolve().parent.parent / "deafconnect_sign_model.joblib"

model = joblib.load(MODEL_PATH)


@csrf_exempt
def predict_sign(request):

    if request.method != "POST":
        return JsonResponse(
            {
                "error": "Only POST requests are allowed."
            },
            status=405
        )

    try:
        data = json.loads(request.body)

        landmarks = data.get("landmarks")

        if landmarks is None:
            return JsonResponse(
                {
                    "error": "Missing 'landmarks' field."
                },
                status=400
            )

        if len(landmarks) != 63:
            return JsonResponse(
                {
                    "error": f"Expected 63 landmark values, received {len(landmarks)}."
                },
                status=400
            )

        features = np.array(
            landmarks,
            dtype=float
        ).reshape(1, -1)

        probabilities = model.predict_proba(features)[0]
        prediction_index = int(np.argmax(probabilities))
        prediction = model.classes_[prediction_index]
        confidence = float(probabilities[prediction_index])

        return JsonResponse(
            {
                "success": True,
                "label": str(prediction),
                "confidence": confidence,
            }
        )

    except Exception as e:

        return JsonResponse(
            {
                "success": False,
                "error": str(e)
            },
            status=500
        )
    
from rest_framework.decorators import api_view
from rest_framework.response import Response

from .models import ISLCategory


@api_view(["GET"])
def isl_categories(request):
    categories = ISLCategory.objects.all().order_by("name")

    data = [
        {
            "id": category.id,
            "name": category.name,
            "description": category.description,
            "icon": category.icon,
        }
        for category in categories
    ]

    return Response({
        "success": True,
        "count": len(data),
        "categories": data,
    })


from .models import ISLPhrase


@api_view(["GET"])
def isl_phrases(request):
    category_id = request.query_params.get("category_id")

    phrases = ISLPhrase.objects.select_related("category").all()

    if category_id:
        phrases = phrases.filter(category_id=category_id)

    data = [
        {
            "id": phrase.id,
            "category_id": phrase.category_id,
            "category_name": phrase.category.name,
            "phrase_text": phrase.phrase_text,
            "description": phrase.description,
            "media_url": phrase.media_url,
        }
        for phrase in phrases.order_by("category__name", "phrase_text")
    ]

    return Response({
        "success": True,
        "count": len(data),
        "phrases": data,
    })
