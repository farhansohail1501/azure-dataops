from pyspark.sql import SparkSession
from pyspark.sql import functions as F

spark = SparkSession.builder.getOrCreate()
df = spark.table("dbw_dataops_dev.silver.bills_clean")

total = df.count()
dupes = total - df.dropDuplicates(["bill_id"]).count()
empty = df.filter(F.col("amount").isNull() | F.col("bill_date").isNull()).count()

print(f"rows={total} duplicates={dupes} empty={empty}")

if total == 0 or dupes > 0 or empty > 0:
    raise Exception("Data check failed")