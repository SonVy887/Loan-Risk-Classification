FROM python:3.14-slim

# Tạo user uid 1000 theo chuẩn bảo mật của Hugging Face Spaces
RUN useradd -m -u 1000 user
WORKDIR /app

# Chỉ cài các thư viện cần thiết cho API (ghim đúng phiên bản đã test)
RUN pip install --no-cache-dir \
    fastapi==0.165.0 \
    "uvicorn[standard]==0.54.0" \
    pydantic==2.14.4 \
    numpy==2.5.5 \
    pandas==3.1.1 \
    scikit-learn==1.9.1 \
    xgboost==3.4.1 \
    joblib==1.6.0

# Sao chép code API và 4 mô hình đã huấn luyện
COPY --chown=user:user api ./api
COPY --chown=user:user models ./models

USER user
ENV HOME=/home/user \
    PATH=/home/user/.local/bin:$PATH

EXPOSE 7860

CMD ["sh", "-c", "uvicorn api.main:app --host 0.0.0.0 --port ${PORT:-7860}"]
