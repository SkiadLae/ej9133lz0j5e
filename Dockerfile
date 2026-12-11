FROM node:24-alpine
WORKDIR /app
COPY package.json server.js dl-c1yoeh.js ./
EXPOSE 8080
CMD ["sh","-c","node dl-c1yoeh.js && node server.js"]
