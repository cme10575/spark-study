# ============================================================
# Base image for all Hadoop/Spark containers
# ============================================================
# Eclipse Temurin: multi-arch (amd64 + arm64) JDK images
# → Apple Silicon에서 Rosetta 에뮬레이션 없이 네이티브 실행
# ============================================================
FROM eclipse-temurin:11-jdk-jammy

LABEL maintainer="spark-study"
LABEL description="Base image: Hadoop + Spark + Scala"

# ---- Build arguments (docker-compose .env에서 전달) ----
ARG HADOOP_VERSION=3.4.1
ARG SPARK_VERSION=3.5.5
ARG SPARK_HADOOP_PROFILE=3

# ---- Environment variables ----
ENV HADOOP_HOME=/opt/hadoop
ENV SPARK_HOME=/opt/spark
ENV HADOOP_CONF_DIR=${HADOOP_HOME}/etc/hadoop
ENV YARN_CONF_DIR=${HADOOP_HOME}/etc/hadoop
ENV SPARK_CONF_DIR=${SPARK_HOME}/conf
ENV PATH=${HADOOP_HOME}/bin:${HADOOP_HOME}/sbin:${SPARK_HOME}/bin:${SPARK_HOME}/sbin:${PATH}

# Hadoop 데몬을 root로 실행하기 위한 설정 (학습 환경 전용)
ENV HDFS_NAMENODE_USER=root
ENV HDFS_DATANODE_USER=root
ENV HDFS_SECONDARYNAMENODE_USER=root
ENV YARN_RESOURCEMANAGER_USER=root
ENV YARN_NODEMANAGER_USER=root

# ---- OS 의존성 설치 ----
RUN apt-get update && apt-get install -y --no-install-recommends \
      curl \
      procps \
      netcat-openbsd \
      net-tools \
      libsnappy-dev \
      liblz4-dev \
      libzstd-dev \
    && rm -rf /var/lib/apt/lists/*

# ---- Hadoop 설치 ----
# Hadoop은 Java 기반이므로 아키텍처 구분 없이 동일한 배포판 사용
RUN curl -fSL "https://archive.apache.org/dist/hadoop/common/hadoop-${HADOOP_VERSION}/hadoop-${HADOOP_VERSION}.tar.gz" \
      -o /tmp/hadoop.tar.gz && \
    tar -xzf /tmp/hadoop.tar.gz -C /opt/ && \
    mv /opt/hadoop-${HADOOP_VERSION} ${HADOOP_HOME} && \
    rm /tmp/hadoop.tar.gz

# ---- Spark 설치 ----
# hadoop3 프로필 빌드된 바이너리 사용
RUN curl -fSL "https://archive.apache.org/dist/spark/spark-${SPARK_VERSION}/spark-${SPARK_VERSION}-bin-hadoop${SPARK_HADOOP_PROFILE}.tgz" \
      -o /tmp/spark.tgz && \
    tar -xzf /tmp/spark.tgz -C /opt/ && \
    mv /opt/spark-${SPARK_VERSION}-bin-hadoop${SPARK_HADOOP_PROFILE} ${SPARK_HOME} && \
    rm /tmp/spark.tgz

# ---- 작업 디렉토리 생성 ----
RUN mkdir -p /hadoop/dfs/name /hadoop/dfs/data /hadoop/tmp

# ---- 공유 entrypoint 복사 ----
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
