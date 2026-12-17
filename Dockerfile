FROM python:3.12-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends nodejs npm \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Frontend/package*.json /tmp/frontend/
RUN cd /tmp/frontend \
    && npm ci \
    && mkdir -p /app/Frontend \
    && cp -a node_modules /app/Frontend/node_modules

COPY Frontend /app/Frontend
RUN cd /app/Frontend \
    && npm ci \
    && npm run build

COPY Backend/requirements.txt /app/Backend/requirements.txt
RUN python -m pip install --upgrade pip \
    && pip install torch --index-url https://download.pytorch.org/whl/cpu \
    && pip install -r /app/Backend/requirements.txt

COPY Backend /app/Backend

WORKDIR /app/Backend
ENV PYTHONUNBUFFERED=1
ENV HOST=0.0.0.0
ENV ENABLE_DAILY_UPDATE=false

CMD ["python", "app.py"]
