Get-CimInstance Win32_PerfFormattedData_Spooler_PrintQueue | Where-Object { $_.Name -like '*ZD420*' } | ForEach-Object { "{0} jobs={1} spooling={2} totalJobs={3} totalPages={4} jobErr={5} notReady={6} outOfPaper={7}" -f $_.Name,$_.Jobs,$_.JobsSpooling,$_.TotalJobsPrinted,$_.TotalPagesPrinted,$_.JobErrors,$_.NotReadyErrors,$_.OutOfPaperErrors }
Get-Date -Format HH:mm:ss
