FROM node:20.19-alpine AS frontend-build

WORKDIR /build/frontend
COPY askcos-aio-min-retro/services/askcos-vue-nginx/askcos_vue/package*.json ./
RUN npm install
COPY askcos-aio-min-retro/services/askcos-vue-nginx/askcos_vue ./
RUN npm run build

FROM mambaorg/micromamba:2.3.1-debian12-slim

USER root
ARG MAMBA_DOCKERFILE_ACTIVATE=1

RUN apt update && apt -y install \
    curl \
    git \
    gcc \
    g++ \
    gnupg \
    make \
    nginx \
    redis-server \
    rabbitmq-server \
    supervisor

RUN curl -fsSL https://pgp.mongodb.com/server-7.0.asc \
    | gpg --dearmor -o /usr/share/keyrings/mongodb-server-7.0.gpg

RUN echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/debian bookworm/mongodb-org/7.0 main" \
    > /etc/apt/sources.list.d/mongodb-org-7.0.list

RUN apt update && apt -y install mongodb-org-server

RUN micromamba create -y -n app python=3.10.12 pip=23.2.1 rdkit=2023.03.3 -c conda-forge

RUN micromamba run -n app pip install \
    bcrypt==4.3.0 \
    "celery[gevent,amqp,redis]"==5.6.2 \
    epam.indigo==1.4.3 \
    "fastapi[standard]"==0.121.3 \
    fastapi-mcp==0.4.0 \
    hdbscan==0.8.33 \
    networkx==2.6.3 \
    pandas==1.5.3 \
    "passlib[bcrypt]"==1.7.4 \
    pillow==10.1.0 \
    protobuf==3.19.0 \
    pulp==2.6.0 \
    pydantic==2.12.4 \
    pymongo==4.4.1 \
    pytest==7.4.1 \
    "python-jose[cryptography]"==3.3.0 \
    python-multipart==0.0.20 \
    pyyaml==6.0.1 \
    requests==2.31.0 \
    scikit-learn==1.0.2 \
    scipy==1.7.3 \
    svgutils==0.3.4 \
    tqdm==4.66.1 \
    uvicorn==0.38.0

RUN micromamba run -n app pip install \
    python-keycloak==3.7.0 \
    rdchiral==1.1.0

RUN micromamba create -y -n retro \
    python=3.9.22 \
    pip=23.2.1 \
    rdkit=2020.09.5 \
    openjdk=11.0.15 \
    pytorch==1.12.1 \
    cpuonly \
    mkl=2023.2.0 \
    rdchiral_cpp=1.1.2 \
    -c pytorch \
    -c conda-forge

RUN micromamba run -n retro pip install \
    fastapi==0.116.1 \
    hdbscan==0.8.33 \
    networkx==2.6.3 \
    opennmt-py==1.2.0 \
    pandas==1.5.3 \
    pebble==5.0.3 \
    pillow==10.1.0 \
    prometheus-client==0.22.1 \
    protobuf==3.19.0 \
    pydantic==2.11.7 \
    requests==2.32.5 \
    rxnmapper==0.3.0 \
    scikit-learn==1.6.1 \
    scipy==1.13.1 \
    tensorflow-cpu==2.7.4 \
    transformers==4.30.2 \
    torch-model-archiver==0.3.1 \
    torchserve==0.3.1 \
    urllib3==2.5.0 \
    uvicorn==0.35.0 \
    zipp==3.23.0

RUN mkdir -p /opt/askcos/config /opt/askcos/init /opt/askcos/scripts /opt/askcos/data /opt/askcos/frontend

# Service source trees are intentionally copied as placeholders for the first pass.
COPY . /opt/askcos/services/askcos2_core
COPY askcos-aio-min-retro/services/template_relevance /opt/askcos/services/template_relevance
COPY askcos-aio-min-retro/services/fast_filter /opt/askcos/services/fast_filter
COPY askcos-aio-min-retro/services/scscore /opt/askcos/services/scscore
COPY askcos-aio-min-retro/services/rxnmapper /opt/askcos/services/rxnmapper
COPY askcos-aio-min-retro/services/expand_one /opt/askcos/services/expand_one
COPY --from=frontend-build /build/frontend/dist /opt/askcos/frontend/dist

COPY askcos-aio-min-retro/env/.env /opt/askcos/config/.env
COPY askcos-aio-min-retro/nginx/nginx.conf /opt/askcos/config/nginx.conf
COPY askcos-aio-min-retro/supervisord.conf /opt/askcos/config/supervisord.conf
COPY askcos-aio-min-retro/entrypoint.sh /opt/askcos/entrypoint.sh
COPY askcos-aio-min-retro/healthcheck.sh /opt/askcos/healthcheck.sh
COPY askcos-aio-min-retro/init/init-data.sh /opt/askcos/init/init-data.sh
COPY askcos-aio-min-retro/init/init-mongo.py /opt/askcos/init/init-mongo.py
COPY askcos-aio-min-retro/scripts/smoke-test.sh /opt/askcos/scripts/smoke-test.sh

RUN apt update && apt -y install wget

RUN mkdir -p /opt/askcos/services/template_relevance/mars && \
    if [ ! -f /opt/askcos/services/template_relevance/mars/reaxys.mar ]; then \
        wget -q --show-progress \
            -O /opt/askcos/services/template_relevance/mars/reaxys.mar \
            "https://www.dropbox.com/s/yry380bd2ik1r4w/reaxys.mar?dl=1"; \
    fi && \
    test -s /opt/askcos/services/template_relevance/mars/reaxys.mar

RUN chmod +x /opt/askcos/entrypoint.sh \
    /opt/askcos/healthcheck.sh \
    /opt/askcos/init/init-data.sh \
    /opt/askcos/scripts/smoke-test.sh

RUN micromamba clean --all --yes

EXPOSE 18080 19100

HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 CMD ["/opt/askcos/healthcheck.sh"]

CMD ["/opt/askcos/entrypoint.sh"]
