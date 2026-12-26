from pyspark.sql import SparkSession
from pyspark.sql import functions as F

spark = SparkSession.builder.getOrCreate()

raw_path = "abfss://bronze@stdataopsdevfs01.dfs.core.windows.net/bills_raw.csv"
target_table = "dbw_dataops_dev.silver.bills_clean"

df = spark.read.csv(raw_path, header=True)

clean = (
    df.dropDuplicates()
      .filter(F.col("customer").isNotNull())
      .filter(F.col("amount").isNotNull())
      .withColumn("amount", F.col("amount").cast("double"))
      .withColumn(
          "bill_date",
          F.coalesce(
              F.expr("try_to_date(bill_date, 'yyyy-MM-dd')"),
              F.expr("try_to_date(bill_date, 'MM/dd/yyyy')"),
          ),
      )
)

clean.write.mode("overwrite").saveAsTable(target_table)