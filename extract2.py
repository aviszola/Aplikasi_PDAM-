import zipfile
z = zipfile.ZipFile("C:\\Users\\LOQ 25\\Downloads\\flutter_sdk.zip")
z.extractall("C:\\Flutter")
z.close()
print("Extraction completed successfully")