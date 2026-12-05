list_database()
{
   echo "========== Databases =========="
   
   local found=0
   
   for db in "$DATABASES_DIR"/*
   do
     if [[ -d "$db" ]]; then
        echo "- $(basename "$db")"
        found=1
     fi
   done
   
   if [[ $found -eq 0 ]]; then
      echo "No databases found."
   fi 
}
