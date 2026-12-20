FROM ubuntu:24.04
RUN apt-get update -qq && apt-get install -y -qq gnucobol make bats bzip2
WORKDIR /perform-thinking
COPY . .
RUN make
CMD ["make", "-s", "review", "determination"]
