# aggregate.awk — читает TSV от normalize.awk, считает метрики
# Вход: ip iso_ts method url status size rtime (tab)
# Выход: RT\tval | URL\tcnt\tpath | IP_ERR\tcnt\tip | SUMMARY\t<пары через пробел>
BEGIN {
    FS = "\t"
    total = 0; s2xx = 0; s3xx = 0; s4xx = 0; s5xx = 0
    total_bytes = 0
    FROM = (FROM != "" ? FROM : "0000-00-00T00:00:00Z")
    TO = (TO != "" ? TO : "9999-99-99T99:99:99Z")
}
{
    ip = $1; iso_ts = $2; method = $3; url = $4
    status = $5 + 0; size = $6 + 0; rtime = $7 + 0
    if (iso_ts < FROM || iso_ts > TO) next
    total++
    cls = int(status / 100)
    if (cls == 2) s2xx++
    else if (cls == 3) s3xx++
    else if (cls == 4) { s4xx++; ip_err[ip]++ }
    else if (cls == 5) { s5xx++; ip_err[ip]++ }
    total_bytes += size
    url_count[url]++
    print "RT\t" rtime
}
END {
    for (u in url_count) print "URL\t" url_count[u] "\t" u
    for (ip in ip_err) print "IP_ERR\t" ip_err[ip] "\t" ip
    print "SUMMARY\ttotal=" total " s2xx=" s2xx " s3xx=" s3xx " s4xx=" s4xx " s5xx=" s5xx " bytes=" total_bytes " n_rtimes=" total
}
