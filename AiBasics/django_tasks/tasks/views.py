from django.shortcuts import render  # Django helper to render HTML templates (not used yet in this file)
from rest_framework.decorators import api_view  # DRF decorator that turns a plain function into an API view
from rest_framework.response import Response  # DRF response class that converts Python data (dict/list) into JSON
from rest_framework import status  # Named HTTP status codes, e.g. status.HTTP_400_BAD_REQUEST


# Create your views here.

@api_view(['GET'])  # Allow only GET requests to this view; other methods get "405 Method Not Allowed"
def add_numbers(request):  # The view function; Django passes the incoming HTTP request as `request`
    a = float(request.query_params.get("a"))  # Read ?a=... from the URL (None if it's missing)
    b = float(request.query_params.get("b"))  # Read ?b=... from the URL (None if it's missing)

    # if a is None or b is None:  # One or both parameters were not sent
    #     return Response(  # Reply with a clear error instead of crashing
    #         {"error": "Both 'a' and 'b' query parameters are required, e.g. ?a=2&b=3"},
    #         status=status.HTTP_400_BAD_REQUEST,  # 400 = the client sent a bad request
    #     )

    try:  # Try converting the text values to numbers
        a = float(a)  # Convert a from text to a number
        b = float(b)  # Convert b from text to a number
    except ValueError:  # float() fails on text like "hello"
        return Response(  # Reply with a clear error instead of crashing
            {"error": "'a' and 'b' must be numbers"},
            status=status.HTTP_400_BAD_REQUEST,  # 400 = the client sent a bad request
        )

    result = a + b  # Add the two numbers
    return Response({"sum": result})  # Send back a JSON response, e.g. {"sum": 5.0}
