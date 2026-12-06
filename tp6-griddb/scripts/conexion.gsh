setcluster cl dockerGridDB FIXED_LIST 172.28.0.10:10001
setclustersql cl dockerGridDB FIXED_LIST 172.28.0.10:20001
setuser admin admin
connect $cl
