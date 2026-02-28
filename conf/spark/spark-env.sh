#!/usr/bin/env bash
# ============================================================
# spark-env.sh — Spark 환경 변수
# ============================================================

# Spark에게 Hadoop 설정 파일 위치를 알려줌
export HADOOP_CONF_DIR=${HADOOP_HOME}/etc/hadoop
export YARN_CONF_DIR=${HADOOP_HOME}/etc/hadoop

# Hadoop의 classpath를 Spark에서 사용 (HDFS 접근에 필요)
export SPARK_DIST_CLASSPATH=$(hadoop classpath)
