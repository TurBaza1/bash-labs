# normalize.awk — парсит Combined Log Format + время ответа
# Разбиваем строку по кавычкам (в CLF ровно 4 пары), это надёжнее regex.
# Выход: TSV — ip, iso_ts, method, url, status, size, rtime
BEGIN {
    malformed = 0
    mon["Jan"]="01"; mon["Feb"]="02"; mon["Mar"]="03"; mon["Apr"]="04"
    mon["May"]="05"; mon["Jun"]="06"; mon["Jul"]="07"; mon["Aug"]="08"
    mon["Sep"]="09"; mon["Oct"]="10"; mon["Nov"]="11"; mon["Dec"]="12"
}
{
    n = split($0, q, "\"")
    if (n < 7) {
        malformed++
        if (STRICT == "1") { print "normalize: некорректная строка " NR ": " $0 > "/dev/stderr"; exit 1 }
        next
    }
    # q[1] = "IP - user [ts] ", q[2]=request, q[3]=" status size ", q[4]=ref, q[6]=ua, q[7]=" rtime"
    split(q[1], h, " ")
    ip = h[1]
    # timestamp между [ и ] внутри q[1]
    ts_start = index(q[1], "[")
    ts_end = index(q[1], "]")
    if (ts_start == 0 || ts_end == 0) { malformed++; if (STRICT=="1"){print "normalize: нет ts " NR > "/dev/stderr"; exit 1} next }
    ts_raw = substr(q[1], ts_start+1, ts_end-ts_start-1)
    day = substr(ts_raw,1,2); mon_name = substr(ts_raw,4,3); year = substr(ts_raw,8,4)
    hour = substr(ts_raw,13,2); min = substr(ts_raw,16,2); sec = substr(ts_raw,19,2)
    mon_num = mon[mon_name]; if (mon_num=="") mon_num="00"
    iso_ts = year "-" mon_num "-" day "T" hour ":" min ":" sec "Z"
    # request
    split(q[2], r, " ")
    method = r[1]; url = r[2]
    # status/size из q[3]
    gsub(/^ +/,"",q[3]); gsub(/ +$/,"",q[3])
    split(q[3], s, " ")
    status = s[1]+0; size = s[2]+0
    # rtime из q[7]
    gsub(/^ +/,"",q[7]); gsub(/ +$/,"",q[7])
    split(q[7], t, " ")
    rtime = t[length(t)]+0
    if (status==0 || rtime==0) { malformed++; if (STRICT=="1"){print "normalize: битые поля " NR > "/dev/stderr"; exit 1} next }
    printf "%s\t%s\t%s\t%s\t%d\t%d\t%d\n", ip, iso_ts, method, url, status, size, rtime
}
END { print "malformed=" malformed > "/dev/stderr" }
