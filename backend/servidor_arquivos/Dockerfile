FROM nginx:alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY imagens /usr/share/nginx/html/imagens

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]

