# Use nginx alpine for smallest image size
FROM nginx:alpine

# Copy the HTML file to nginx's default HTML directory
COPY index.html /usr/share/nginx/html/

# Expose port 80
EXPOSE 80

# nginx:alpine already has a CMD to start nginx, so we don't need to specify it
