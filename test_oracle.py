
import oracledb
import os

connection = None

try:
    connection = oracledb.connect(
        user="MOUMINAT_ADMIN",
        password= os.getenv("ORACLE_PASSWORD"),
        dsn="localhost:1521/grpc_28538_mouminat_estemp_db"
    )

    cursor = connection.cursor()
    cursor.execute("SELECT USER FROM DUAL")

    result = cursor.fetchone()
    print("Connection successful!")
    print("Connected user:", result[0])

    cursor.close()

except Exception as error:
    print("Connection failed:", error)

finally:
    if connection:
        connection.close()
