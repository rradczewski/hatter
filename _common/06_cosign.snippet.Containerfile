COPY --from=ghcr.io/sigstore/cosign/cosign:v3.1.6@sha256:513fd126c4287646111bd8e40c52ec2f49d81e7a1021ee09cef3e456c359812e \
    /ko-app/cosign \
    /usr/bin/cosign