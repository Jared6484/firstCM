FROM pytorch/pytorch:2.1.0-cuda11.8-cudnn8-runtime

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    libgl1-mesa-glx \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender1 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app/src

COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip && \
    pip uninstall -y opencv-python opencv-contrib-python || true && \
    pip install --no-cache-dir -r requirements.txt

COPY src/ .

EXPOSE 8000

LABEL server.openapi='{"openapi":"3.0.0","servers":[{"url":"http://localhost:8000"}],"paths":{"/infer":{"post":{"operationId":"infer","responses":{"200":{}}}}}}'

USER 5000

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]
