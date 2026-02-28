package com.sparkstudy

import org.apache.spark.sql.SparkSession
import scala.math.random

/**
 * PiEstimate — 몬테카를로 방법으로 Pi 값 추정
 *
 * 원리:
 *   1x1 정사각형 안에 랜덤 점을 찍습니다.
 *   반지름 1인 원(1/4 원) 안에 들어가는 점의 비율 ≈ π/4
 *   따라서 π ≈ 4 × (원 안의 점 수 / 전체 점 수)
 *
 * HDFS I/O 없이 순수 연산만 수행하므로,
 * YARN 리소스 할당이 제대로 동작하는지 테스트하기 좋습니다.
 *
 * 실행 방법:
 *   spark-submit \
 *     --class com.sparkstudy.PiEstimate \
 *     --master yarn \
 *     --deploy-mode client \
 *     spark-pi-estimate-1.0.0.jar \
 *     1000000
 */
object PiEstimate {

  def main(args: Array[String]): Unit = {
    val numSamples = if (args.length > 0) args(0).toLong else 1000000L

    val spark = SparkSession.builder()
      .appName("PiEstimate")
      .getOrCreate()

    println(s"=== Pi Estimate (samples: $numSamples) ===")

    val count = spark.sparkContext.parallelize(1L to numSamples)
      .map { _ =>
        val x = random()
        val y = random()
        if (x * x + y * y <= 1) 1L else 0L
      }
      .reduce(_ + _)

    val pi = 4.0 * count / numSamples
    println(s"Pi is approximately $pi")

    spark.stop()
  }
}
