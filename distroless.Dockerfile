ARG PYTHON_BUILDER_IMAGE=python:3.13-slim-bookworm@sha256:e66df2153a7cc47b4438848efb65e2d9442db4330db9befaee5107fc75464959
ARG GOOGLE_DISTROLESS_BASE_IMAGE=gcr.io/distroless/cc-debian12:nonroot@sha256:189bd2ce1f7750193c2c10220d9201ba38c11e30fbb75b036606829fadbc81b1

## -------------- layer to give access to newer python + its dependencies ------------- ##

FROM ${PYTHON_BUILDER_IMAGE} AS python-base

## ------------------------------- distroless base image ------------------------------ ##

FROM ${GOOGLE_DISTROLESS_BASE_IMAGE}

## ------------------------- copy python itself from builder -------------------------- ##

# this carries more risk than installing it fully, but makes the image a lot smaller
COPY --from=python-base /usr/local/lib/ /usr/local/lib/
COPY --from=python-base /usr/local/bin/python /usr/local/bin/python3
COPY --from=python-base /etc/ld.so.cache /etc/

## -------------------------- add common compiled libraries --------------------------- ##

# see lib_linker.sh for how these tmp paths get generated
COPY --from=python-base /lib/x86_64-linux-gnu/libz.so.1 /lib/x86_64-linux-gnu/
COPY --from=python-base /usr/lib/x86_64-linux-gnu/libffi* /usr/lib/x86_64-linux-gnu/
COPY --from=python-base /lib/x86_64-linux-gnu/libexpat* /lib/x86_64-linux-gnu/

ENTRYPOINT ["/usr/local/bin/python"]