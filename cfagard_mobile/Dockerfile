# File: cfagard_mobile/Dockerfile
FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app
COPY pubspec.yaml /app/pubspec.yaml
RUN flutter pub get
COPY . /app
RUN flutter config --enable-web
RUN flutter build web --release

FROM nginx:alpine
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
