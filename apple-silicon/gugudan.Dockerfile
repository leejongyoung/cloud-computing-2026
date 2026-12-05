FROM alpine:3.23 AS build
RUN apk add --no-cache g++
WORKDIR /app
COPY gugudan.cpp ./
RUN g++ -o gugudan gugudan.cpp

FROM alpine:3.23
RUN apk add --no-cache libstdc++
WORKDIR /app
COPY --from=build /app/gugudan ./
CMD ["./gugudan"]
