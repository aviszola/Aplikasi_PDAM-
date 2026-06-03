import zipfile, os
z = zipfile.ZipFile("C:\\RPL 1\\flutter_windows_3.32.7-stable.zip")
z.extractall("C:\\Flutter")
z.close()
print("Extraction completed successfully")