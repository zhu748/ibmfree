log_format edge_minimal '$time_iso8601 $request_method $status $body_bytes_sent $request_time';

server {
    listen 127.0.0.1:{{ORIGIN_PORT}} default_server;
    server_name _;
    server_tokens off;
    access_log /var/log/nginx/access.log edge_minimal;
    error_page 404 =404 @edge_not_found;

    return 404;

    location @edge_not_found {
        default_type text/html;
        return 404 '<!doctype html><html lang="en"><title>Not Found</title><h1>Not Found</h1></html>';
    }
}

server {
    listen 127.0.0.1:{{ORIGIN_PORT}};
    server_name {{PUBLIC_DOMAIN}};
    server_tokens off;
    access_log /var/log/nginx/access.log edge_minimal;
    absolute_redirect off;
    error_page 403 404 =404 @edge_not_found;

    root {{SITE_ROOT}};
    index index.html;
    autoindex off;

{{PROXY_LOCATION}}

    location / {
        try_files $uri $uri/ =404;
    }

    location ~ /\. {
        return 404;
        access_log off;
        log_not_found off;
    }

    location ~* (\.bak($|[./])|\.restore\.|\.(old|orig|save|swp|tmp)$|~$|/(config\.json|client\.txt|tunnel\.token|vless-keys\.json|install-state\.json)$) {
        return 404;
    }

    location @edge_not_found {
        default_type text/html;
        return 404 '<!doctype html><html lang="en"><title>Not Found</title><h1>Not Found</h1></html>';
    }
}
