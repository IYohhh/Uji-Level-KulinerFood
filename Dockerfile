FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app

COPY mobile/pubspec.* ./
RUN flutter pub get

COPY mobile/ ./
RUN flutter build web --release

FROM nginx:alpine

COPY mobile/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]