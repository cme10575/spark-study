// ============================================================
// WordCount — Spark 샘플 애플리케이션
// ============================================================
// Spark 의존성은 "provided" 스코프: 클러스터에 이미 존재하므로
// 빌드된 JAR에 포함하지 않습니다 → JAR 크기가 작아집니다.
// ============================================================

name := "spark-wordcount"
version := "1.0.0"
scalaVersion := "2.12.18"

libraryDependencies ++= Seq(
  "org.apache.spark" %% "spark-core" % "3.5.5" % "provided",
  "org.apache.spark" %% "spark-sql"  % "3.5.5" % "provided"
)

// sbt-assembly: META-INF 충돌 해결 전략
assembly / assemblyMergeStrategy := {
  case PathList("META-INF", xs @ _*) => MergeStrategy.discard
  case x                             => MergeStrategy.first
}

assembly / assemblyJarName := "spark-wordcount-1.0.0.jar"
