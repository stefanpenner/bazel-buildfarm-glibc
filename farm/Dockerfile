ARG UBUNTU=22.04
FROM bazelbuild/buildfarm-worker:2.19.1 AS buildfarm
FROM ubuntu:${UBUNTU}
RUN apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev openjdk-21-jre-headless
COPY --from=buildfarm /app/build_buildfarm /app/build_buildfarm
COPY worker.sh /worker.sh
ENTRYPOINT ["/bin/sh", "/worker.sh"]
