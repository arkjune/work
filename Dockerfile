FROM nginx:alpine
COPY work/ /usr/share/nginx/html/
EXPOSE 80
