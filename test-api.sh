#!/bin/bash

# Minikube 서비스 URL 자동 조회 (고정 사용 시 BASE_URL="http://192.168.49.2:30080")
BASE_URL=$(minikube service fastcampus-loan-svc --url)
echo "=== 테스트 대상 서버: $BASE_URL ==="

echo -e "\n[1] 약관 등록 (POST /terms)"
curl -s -X POST "$BASE_URL/terms" \
  -H "Content-Type: application/json" \
  -d '{"name": "대출 이용약관", "termsDetailUrl": "https://example.com"}' | jq .

echo -e "\n[2] 약관 전체 조회 (GET /terms)"
curl -s -X GET "$BASE_URL/terms" | jq .

echo -e "\n[3] 대출 상담 등록 (POST /counsels)"
curl -s -X POST "$BASE_URL/counsels" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "홍길동",
    "cellPhone": "010-1234-5678",
    "email": "hong@example.com",
    "memo": "신용대출 한도 문의",
    "address": "경기도 시흥시 정왕동",
    "addressDetail": "101동 101호",
    "zipCode": "15000"
  }' | jq .

echo -e "\n[4] 대출 신청 등록 (POST /applications)"
curl -s -X POST "$BASE_URL/applications" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "홍길동",
    "cellPhone": "010-1234-5678",
    "email": "hong@example.com",
    "hopeAmount": 50000000
  }' | jq .

echo -e "\n[5] 대출 심사 등록 (POST /judgments)"
curl -s -X POST "$BASE_URL/judgments" \
  -H "Content-Type: application/json" \
  -d '{
    "applicationId": 1,
    "name": "홍길동",
    "approvalAmount": 30000000
  }' | jq .

echo -e "\n=== 테스트 완료 ==="
