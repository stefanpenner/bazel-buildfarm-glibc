set -eu
version=$(getconf GNU_LIBC_VERSION | cut -d' ' -f2)
cat /farm.yml > /worker.yml
cat >> /worker.yml <<CONFIG
worker:
  sandboxSettings:
    alwaysUseCgroups: false
  publicName: $(cat /etc/hostname):8981
  dequeueMatchSettings:
    allowUnmatched: false
    properties:
      - name: glibc
        value: "$version"
CONFIG
exec java -XX:ActiveProcessorCount=2 -jar /app/build_buildfarm/buildfarm-shard-worker_deploy.jar /worker.yml
