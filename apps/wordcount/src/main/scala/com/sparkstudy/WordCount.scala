package com.sparkstudy

import org.apache.spark.sql.SparkSession

/**
 * WordCount — 분산 컴퓨팅의 "Hello World"
 *
 * 이 애플리케이션의 동작:
 *   1. HDFS에서 텍스트 파일을 읽습니다
 *   2. 각 줄을 단어로 분리합니다
 *   3. 각 단어의 출현 횟수를 셉니다
 *   4. 결과를 HDFS에 저장합니다
 *
 * 실행 방법:
 *   spark-submit \
 *     --class com.sparkstudy.WordCount \
 *     --master yarn \
 *     --deploy-mode client \
 *     spark-wordcount-1.0.0.jar \
 *     hdfs://namenode:9000/user/root/input/sample.txt \
 *     hdfs://namenode:9000/user/root/output/wordcount
 */
object WordCount {

  def main(args: Array[String]): Unit = {
    if (args.length < 2) {
      System.err.println("Usage: WordCount <input-path> <output-path>")
      System.exit(1)
    }

    val inputPath  = args(0)
    val outputPath = args(1)

    // SparkSession: Spark의 통합 진입점
    // YARN 위에서 실행할 때, ResourceManager와 자동으로 리소스를 협상합니다.
    val spark = SparkSession.builder()
      .appName("WordCount")
      .getOrCreate()

    println(s"=== WordCount ===")
    println(s"Input:  $inputPath")
    println(s"Output: $outputPath")
    println(s"Master: ${spark.sparkContext.master}")

    // RDD 방식의 WordCount (Spark의 기본 추상화)
    val textRDD = spark.sparkContext.textFile(inputPath)

    val wordCounts = textRDD
      .flatMap(line => line.split("\\W+"))     // 비단어 문자로 분리
      .filter(_.nonEmpty)                       // 빈 문자열 제거
      .map(word => (word.toLowerCase, 1))       // (단어, 1) 쌍 생성
      .reduceByKey(_ + _)                       // 같은 단어끼리 합산
      .sortBy(_._2, ascending = false)          // 빈도 내림차순 정렬

    // HDFS에 저장 (이 시점에 실제 연산이 실행됨 — lazy evaluation)
    wordCounts.saveAsTextFile(outputPath)

    // 상위 20개 단어를 드라이버 로그에 출력
    println("\n=== Top 20 Words ===")
    wordCounts.take(20).foreach { case (word, count) =>
      println(f"  $word%-20s $count%d")
    }

    spark.stop()
  }
}
