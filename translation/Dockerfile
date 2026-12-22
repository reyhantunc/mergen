FROM python:3.11-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
RUN pip install --no-cache-dir ctranslate2==4.6.0 sentencepiece==0.2.0
WORKDIR /app
COPY --from=model / /models/quickmt-en-tr
COPY translation/service.py /app/service.py
USER 1654:1654
EXPOSE 8080
CMD ["python", "service.py"]