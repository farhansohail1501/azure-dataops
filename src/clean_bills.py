from pyspark.sql import SparkSession
from pyspark.sql import functions as F

RAW_PATH = "abfss://bronze@stdataopsdevfs01.dfs.core.windows.net/bills_raw.csv"
TARGET_TABLE = "dbw_dataops_dev.silver.bills_clean"


def clean_bills(df):
    return (
        df.dropDuplicates()
          .filter(F.col("customer").isNotNull())
          .filter(F.col("amount").isNotNull())
          .withColumn("amount", F.col("amount").cast("double"))
          .withColumn(
              "bill_date",
                F.coalesce(
                  F.expr("to_date(try_to_timestamp(bill_date, 'yyyy-MM-dd'))"),
                  F.expr("to_date(try_to_timestamp(bill_date, 'MM/dd/yyyy'))"),
              ),
          )
    )


if __name__ == "__main__":
    spark = SparkSession.builder.getOrCreate()
    df = spark.read.csv(RAW_PATH, header=True)
    clean_bills(df).write.mode("overwrite").saveAsTable(TARGET_TABLE)