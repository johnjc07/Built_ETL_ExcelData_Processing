# selecting a interpreter for downlaoding file and network activities Loading layer (Extract)  ->  Bash

# #! = called as shebang, using #! together doesn't make the code as commented,  /bin - file which holds the binaries which is needed for the shell to communicate with our sys os, /bash - the interpreter

#!/bin/bash

# using set-e to immediately stop the pipeline if any layer of process fails, to catch the error and making debugging easy

set -e

# creating dir, defining the source to download and to save them, path to place them

echo "Defining paths and variables for the excel file"

Target_Dir="/home/johnjc/excel_processing"

echo "source of data - from where it's being downloaded"

Source_URL="https://go.microsoft.com/fwlink/?LinkID=521962"

File_Name="In_Financial_Data.xlsx"

echo "Path to store the downloaded file"

Download_Path="$Target_Dir/$File_Name"

echo "Path to store the cleaned / transformed excel data"

Output_Path="$Target_Dir/Out_Financial_Data.csv"


# ------Extraction Layer--------


echo "use eventhough created a dir , to check if dir exists and the path currently in , if yes the -p ignore it, otherwise created a dir automatically"

mkdir -p "$Target_Dir"

echo "downloading a excel file from : $Source_URL in the  internet, using wget"

wget -O "$Download_Path" "$Source_URL"


echo " Downloading completed and it saved to : $Download_Path"

echo "using python/pandas with python interpreter inside the .venv "

echo " forcing the bash to use the venv's python interpreter to make use of the dependencies to execute the python code"

"$Target_Dir/.venv/bin/python3" << EOF 

try:

  import pandas as pd 
  import sys

  # load excel file

  df_Read_Excel=pd.read_excel("$Download_Path")

  # printing the data shape in file ( rows and columns)

  print("Original_Excel_Dshape : ", df_Read_Excel.shape)
 
  # print first 5 rows

  print("first 5 rows : \n" , df_Read_Excel.head())

  # printing last 5 rows

  print("Last 5 rows : \n " , df_Read_Excel.tail())

  # filtering rows
  
  Segment_Midmarket = df_Read_Excel[df_Read_Excel['Segment'] == 'Midmarket']

  print(Segment_Midmarket)

  # Sorting rows asc and desc
  
  Sort_Values_Gross_Sales = df_Read_Excel.sort_values(by='Gross Sales')

  Sort_Values_Gross_Sales_Desc = df_Read_Excel.sort_values(by='Gross Sales', ascending = False)

  print(Sort_Values_Gross_Sales)
 
  print(Sort_Values_Gross_Sales_Desc)
  
  # exporting the  data to csv path that is defined in bash
  
  df_Read_Excel.to_csv("$Output_Path", index = False)

  print("Data saved successfully saved to the" '$Output_Path' "to csv format and passed to location defined in bash ")  

except Exception as e:
   
  print("Error occured while reading the excel file:", str(e))
  
  sys.exit(1)

print("script executed successfully")

  

EOF




