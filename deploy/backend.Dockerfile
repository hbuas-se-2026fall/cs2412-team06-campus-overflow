# Lab8 后端镜像：三阶段（Maven 编译 -> jlink 定制 JRE -> 最小运行时）
# 阶段 1 用 glibc 的 Temurin 跑 Maven；阶段 2 换成 alpine 版 JDK 生成 JRE，避免 musl/glibc 不兼容；
# 阶段 3 的运行时里没有 JDK、没有源码、没有构建工具，只有定制 JRE 与 jar。
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src
COPY backend/pom.xml ./pom.xml
COPY backend/ ./
# checkstyle 规则集位于仓库根 config/，pom 以 ../config 相对 backend 引用，需一并带入镜像（#48）
COPY config/ /config/
RUN mvn -B -DskipTests clean package

# jlink 只保留运行所需模块：Spring Boot + Hibernate + MySQL 驱动 + 虚拟线程用到的并发包。
# java.desktop 由部分 XML/日期库间接引用；jdk.crypto.ec 供 TLS；jdk.zipfs 供 jar/zip 读取。
# 在 alpine 版 JDK 里生成，保证产出的 JRE 与阶段 3 的 musl 运行时一致。
FROM eclipse-temurin:21-jdk-alpine AS jre
RUN jlink \
      --add-modules java.base,java.logging,java.naming,java.net.http,java.sql,java.xml,java.instrument,java.management,java.desktop,java.transaction.xa,jdk.unsupported,jdk.crypto.ec,jdk.zipfs,jdk.management,java.security.jgss,java.security.sasl,jdk.charsets \
      --strip-debug --no-header-files --no-man-pages --compress=zip-6 \
      --output /opt/jre

FROM alpine:3.20
RUN apk add --no-cache wget \
 && addgroup -S app && adduser -S -G app app
WORKDIR /app
COPY --from=jre /opt/jre /opt/jre
COPY --from=build /src/co-bootstrap/target/campus-overflow.jar app.jar
ENV JAVA_HOME=/opt/jre \
    PATH=/opt/jre/bin:$PATH \
    JAVA_OPTS="-XX:MaxRAMPercentage=70 -XX:+ExitOnOutOfMemoryError -Duser.timezone=UTC"
USER app
EXPOSE 8080
ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -jar app.jar"]
