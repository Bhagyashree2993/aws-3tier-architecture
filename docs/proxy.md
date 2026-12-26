# Configure the Nginx Reverse Proxy (Web Tier)

Run these on **web-server-1**. `scripts/web-userdata.sh` does this automatically at launch.

## 1. Install the configuration

```bash
sudo cp app-repo/nginx.conf /etc/nginx/nginx.conf
sudo sed -i "s#internal-private-Loadbalancer-DNS#<INTERNAL-ALB-DNS>#" /etc/nginx/nginx.conf
```

The `/api/` block forwards requests to the internal ALB. The trailing slash in `proxy_pass` strips the `/api/` prefix, so `/api/submit` reaches Flask as `/submit`.

## 2. Validate and restart

```bash
sudo nginx -t
sudo systemctl restart nginx
sudo systemctl status nginx --no-pager
```

Expected:

```text
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
Active: active (running)
```

## 3. Verify the proxy

```bash
curl http://localhost/api/          # {"status":"Flask is running"}
```

Then open `http://<PUBLIC-ALB-DNS>` in a browser and submit the form.

## Troubleshooting

```bash
sudo tail -n 20 /var/log/nginx/error.log
sudo nginx -s reload
```
