
mkdir "F:\HR External Vacancies\in_old"
C:\Windows\SysWOW64\robocopy.exe "F:\HR External Vacancies\in_new" "F:\HR External Vacancies\in_old" /e /move /MINAGE:3  /copyall /NFL /NDL /NJH /NJS /nc /ns /np
rmdir "F:\HR External Vacancies\in_old" /s /q

C:\Windows\SysWOW64\robocopy.exe "F:\HR External Vacancies\in" "F:\HR External Vacancies\in_new" /s /maxage:3 /copyall /NFL /NDL /NJH /NJS /nc /ns /np
