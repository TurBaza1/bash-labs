BEGIN {
    srand(42)
    n = (LINES+0 ? LINES : 100000)
    split("192.168.1.1 10.0.0.5 172.16.0.10 2001:db8::1 192.168.1.100 10.0.0.99 2001:db8::dead:beef 198.51.100.7", ips, " ")
    n_ips = 8
    split("GET POST PUT DELETE HEAD PATCH", methods, " ")
    n_methods = 6
    split("/index.html /api/v1/users /api/v1/orders /static/style.css /images/logo.png /search?q=test&page=1 /health /login /dashboard /api/v2/products /api/v1/users/42 /favicon.ico", urls, " ")
    n_urls = 12
    split("200 200 200 200 201 301 302 304 400 401 403 404 404 500 502 503", statuses, " ")
    n_statuses = 16
    split("Mozilla/5.0 curl/7.68.0 PostmanRuntime/7.28 Googlebot/2.1", agents, " ")
    n_agents = 4
    for (i = 1; i <= n; i++) {
        if (rand() < 0.05) {
            print "CORRUPTED LINE " i
            continue
        }
        ip = ips[int(rand()*n_ips)+1]
        method = methods[int(rand()*n_methods)+1]
        url = urls[int(rand()*n_urls)+1]
        status = statuses[int(rand()*n_statuses)+1]
        size = int(rand()*100000)
        agent = agents[int(rand()*n_agents)+1]
        day = int(rand()*28)+1
        hour = int(rand()*24)
        min = int(rand()*60)
        sec = int(rand()*60)
        rtime = int(rand()*5000)
        printf "%s - - [%02d/Oct/2026:%02d:%02d:%02d +0000] \"%s %s HTTP/1.1\" %s %d \"-\" \"%s\" %d\n", ip, day, hour, min, sec, method, url, status, size, agent, rtime
    }
}
