# syntax=docker/dockerfile:1
# The orchestrator in Telvax (telvax/ at the root of the repository), as a Lambda image. The AWS Lambda Web Adapter
# turns each invocation of AppSync into `POST /events` with the event as its body (the default pass-through path of the
# adapter), and gives the answer back as the result of the function. The readiness check is `/healthz`.
# Built by docker-upload.sh when `orchestrator_runtime = "telvax"`, from the root of the repository:
#   docker build -f infra/lambdas/orchestrator/telvax.Dockerfile .
# Until the packages are in the registry (telvax/telvax#390), a registry made from their repositories can be put in
# telvax/.registry and named with --build-arg TVPM_REGISTRY=/app/.registry.

ARG TELVAX_IMAGE=ghcr.io/telvax/telvax:latest
FROM ${TELVAX_IMAGE} AS builder
ARG TVPM_REGISTRY=https://telvax.github.io/registry
ENV TVPM_REGISTRY=${TVPM_REGISTRY}
WORKDIR /app
COPY telvax/ .
RUN tvpm install && mkdir -p /out && telvax build --serve src/main.tvx -o /out/service

FROM builder AS test
RUN for f in src/*_test.tvx; do telvax test "$f" || exit 1; done

FROM gcr.io/distroless/base-nossl-debian12:nonroot AS runtime
# Without OpenSSL, which the binary does not use (the libssl3 of cc-debian12 keeps CVEs that scanners flag).
COPY --from=builder /lib/*-linux-gnu/libgcc_s.so.1 /usr/lib/
COPY --from=public.ecr.aws/awsguru/aws-lambda-adapter:0.8.4 /lambda-adapter /opt/extensions/lambda-adapter
COPY --from=builder /out/service /service
ENV PORT=8080 AWS_LWA_PORT=8080 AWS_LWA_READINESS_CHECK_PATH=/healthz
EXPOSE 8080
USER 65532:65532
ENTRYPOINT ["/service"]
