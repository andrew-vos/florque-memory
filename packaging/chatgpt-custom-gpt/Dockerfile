FROM scratch
COPY dist/mem /mem
EXPOSE 8420
ENTRYPOINT ["/mem", "serve", "--host", "0.0.0.0", "--port", "8420", "--db", "/data/graph.jsonl"]
