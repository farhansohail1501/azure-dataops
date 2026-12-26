import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "src"))

import pytest
from pyspark.sql import SparkSession
from clean_bills import clean_bills

@pytest.fixture(scope="session")
def spark():
    return (
        SparkSession.builder.master("local[1]")
        .config("spark.driver.bindAddress", "127.0.0.1")
        .config("spark.driver.host", "127.0.0.1")
        .getOrCreate()
    )

def test_clean_bills(spark):
    rows = [
        ("1", "Ali", "120.50", "2026-12-01"),
        ("1", "Ali", "120.50", "2026-12-01"),
        ("2", "Sara", None, "2026-12-02"),
        ("3", "John", "89.99", "12/03/2026"),
        ("4", None, "45.00", "2026-12-04"),
    ]
    df = spark.createDataFrame(rows, ["bill_id", "customer", "amount", "bill_date"])

    result = clean_bills(df).collect()

    assert len(result) == 2
    john = [r for r in result if r.customer == "John"][0]
    assert str(john.bill_date) == "2026-12-03"