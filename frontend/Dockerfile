# ──────────────────────────────────────────
# Frontend Dockerfile
# Serves static HTML via nginx and proxies
# /api/* requests to the backend container
# ──────────────────────────────────────────
FROM nginx:1.27-alpine

# Remove default nginx config
RUN rm /etc/nginx/conf.d/default.conf

# Copy our custom nginx config
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy static frontend files
COPY index.html /usr/share/nginx/html/index.html

# nginx listens on port 80
EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
