
FROM debian:bookworm-slim AS build

RUN apt-get update && apt-get install -y \
    curl git unzip xz-utils zip libglu1-mesa ca-certificates \
    && rm -rf /var/lib/apt/lists/*

ENV FLUTTER_HOME=/opt/flutter
ENV PATH="${FLUTTER_HOME}/bin:${FLUTTER_HOME}/bin/cache/dart-sdk/bin:${PATH}"

RUN git clone https://github.com/flutter/flutter.git \
    --branch 3.44.8 --depth 1 ${FLUTTER_HOME}

RUN flutter doctor -v
RUN flutter config --enable-web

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
