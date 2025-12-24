#!/bin/bash

BASE_URL="http://localhost:8081"

echo "==========================================="
echo "Testing Rideshare API Endpoints"
echo "==========================================="

echo ""
echo "test 1: Get Rides (Core Rides API)"
echo "GET $BASE_URL/api/rides"
curl -s "$BASE_URL/api/rides"
echo ""

echo ""
echo "test 2: Get Analytics Overview (Core Analytics API)"
echo "GET $BASE_URL/api/analytics/overview"
curl -s "$BASE_URL/api/analytics/overview"
echo ""

echo ""
echo "test 3: Register User (Auth API)"
echo "POST $BASE_URL/api/auth/register"
curl -s -X POST "$BASE_URL/api/auth/register" \
     -H "Content-Type: application/json" \
     -d '{"username": "testuser", "password": "password123"}'
echo ""

echo ""
echo "test 4: Login User (Auth API)"
echo "POST $BASE_URL/api/auth/login"
curl -s -X POST "$BASE_URL/api/auth/login" \
     -H "Content-Type: application/json" \
     -d '{"username": "testuser", "password": "password123"}'
echo ""

echo ""
echo "==========================================="
echo "Done."
