# 2026년 기준: quay.io/minio/minio 이미지는 인증 오류(401), dl.min.io 바이너리는 410을 반환한다.
# 공식 GitHub 릴리스의 바이너리를 내려받고 SHA-256을 검증해 이미지를 직접 만든다.
FROM alpine:3.23
ARG MINIO_RELEASE=RELEASE.2025-09-07T16-13-09Z
ARG TARGETARCH
RUN apk add --no-cache curl ca-certificates \
 && curl -fsSLo /usr/local/bin/minio "https://github.com/minio/minio/releases/download/${MINIO_RELEASE}/minio.linux-${TARGETARCH}.${MINIO_RELEASE}" \
 && curl -fsSL "https://github.com/minio/minio/releases/download/${MINIO_RELEASE}/minio.linux-${TARGETARCH}.${MINIO_RELEASE}.sha256sum" \
    | awk '{print $1"  /usr/local/bin/minio"}' | sha256sum -c - \
 && chmod +x /usr/local/bin/minio
ENTRYPOINT ["minio"]
