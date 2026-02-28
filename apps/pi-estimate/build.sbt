// ============================================================
// PiEstimate — 몬테카를로 방법으로 Pi 추정
// ============================================================
// HDFS I/O 없이 순수 연산만 수행하는 예제.
// YARN 리소스 할당과 spark-submit 모드 테스트에 유용합니다.
// ============================================================

name := "spark-pi-estimate"
version := "1.0.0"
scalaVersion := "2.12.18"

libraryDependencies ++= Seq(
  "org.apache.spark" %% "spark-core" % "3.5.5" % "provided",
  "org.apache.spark" %% "spark-sql"  % "3.5.5" % "provided"
)

assembly / assemblyMergeStrategy := {
  case PathList("META-INF", xs @ _*) => MergeStrategy.discard
  case x                             => MergeStrategy.first
}

assembly / assemblyJarName := "spark-pi-estimate-1.0.0.jar"
