#!/bin/bash
set -e

export $(grep -v '^#' .env | xargs)

echo "1. 기존 실행 중인 애플리케이션 종료..."
pkill -f "fastcampus-loan" || true

echo "2. MySQL 컨테이너 실행..."
docker-compose up -d

echo "3. MySQL 준비 대기 (10초)..."
sleep 10

echo "4. 프로젝트 빌드..."
./gradlew clean bootJar -x test

JAR_FILE=$(find build/libs -name "*.jar" ! -name "*plain.jar" | head -n 1)

echo "5. 애플리케이션 실행 ($JAR_FILE)..."
SPRING_DATASOURCE_URL="jdbc:mysql://localhost:${MYSQL_PORT}/${MYSQL_DATABASE}?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Seoul&characterEncoding=UTF-8" \
SPRING_DATASOURCE_DRIVER_CLASS_NAME="com.mysql.cj.jdbc.Driver" \
SPRING_DATASOURCE_USERNAME="root" \
SPRING_DATASOURCE_PASSWORD="${MYSQL_ROOT_PASSWORD}" \
SPRING_JPA_DATABASE_PLATFORM="org.hibernate.dialect.MySQL8Dialect" \
SPRING_JPA_HIBERNATE_DDL_AUTO="update" \
nohup java -jar "$JAR_FILE" > app.log 2>&1 &

echo "실행 완료! 로그 확인: tail -f app.log"
