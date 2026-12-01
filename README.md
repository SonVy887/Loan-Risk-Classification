# Loan Approval Classification — Đồ Án Machine Learning

Hệ thống Machine Learning tác vụ **Binary Classification** dự đoán và giải thích rủi ro phê duyệt khoản vay, triển khai đầy đủ theo chuẩn End-to-End gồm: **Jupyter Notebooks (EDA, Preprocessing, Training, Tuning, XAI)** → **Model Artifacts (`.joblib`)** → **REST API (`FastAPI`)** → **Web UI (`React + Vite`)** → **Container (`Docker`)**.

- **Dataset:** [Loan Approval | Classification (Kaggle)](https://www.kaggle.com/datasets/sumit12100012/loan-approval-classification) (`45.000` bản ghi gốc → `44.993` bản ghi sạch sau khi lọc 7 outlier `person_age > 100`, `13` đặc trưng đầu vào, biến mục tiêu `loan_status`: `0` = Từ chối, `1` = Được duyệt).

---

## Steps involved in setting up the project

**Step 01:** Đảm bảo máy đã cài **Python >= 3.12** (đã kiểm thử trên **Python 3.14.4**), `pip` và **Node.js** (nếu chạy phần giao diện `web/`).

**Step 02:** Clone repository về máy:
```bash
git clone <url-repository>
```

**Step 03:** Di chuyển vào thư mục gốc của dự án:
```bash
cd "Machine Learning"
```

**Step 04:** Tạo và kích hoạt môi trường ảo (Virtual Environment):
```bash
# Create Virtual Environment
python -m venv .venv

# Activate Created Virtual Environment
# For Unix / macOS:
source ./.venv/bin/activate

# For Windows (PowerShell):
.\.venv\Scripts\Activate.ps1
```

**Step 05:** Cài đặt các thư viện Python đã được ghim cứng phiên bản:
```bash
pip install -r requirements.txt
```

**Step 06:** Theo dõi cấu trúc thư mục dự án bên dưới để chạy Notebook, API, Test hoặc Web UI.

---

## Project Directory Structure

```text
├── Machine Learning                           <- Thư mục gốc của dự án
│   ├── api                                    <- Backend REST API (FastAPI)
│   │   ├── __init__.py                        <- Khai báo Python package cho api
│   │   ├── main.py                            <- Khởi tạo app, CORS và các endpoint API
│   │   ├── predictor.py                       <- Nạp 4 model .joblib, dự đoán & tính TreeSHAP
│   │   └── schemas.py                         <- Kiểm tra dữ liệu đầu vào & quy đổi VND/USD
│   ├── data                                   <- Dữ liệu huấn luyện và kiểm thử
│   │   ├── processed                          <- Tập train.csv (80%) & test.csv (20%) đã làm sạch
│   │   └── raw                                <- Dữ liệu gốc loan_data.csv (45.000 dòng)
│   ├── models                                 <- Lưu Model Artifacts & kết quả đánh giá
│   │   ├── logistic_regression.joblib         <- Pipeline Logistic Regression
│   │   ├── svm.joblib                         <- Pipeline LinearSVC (Calibrated)
│   │   ├── random_forest.joblib               <- Pipeline Random Forest
│   │   ├── xgboost.joblib                     <- Best Model (Pipeline XGBoost đã tuning)
│   │   └── metadata.json                      <- Chỉ số đánh giá & Confusion Matrix 4 mô hình
│   ├── notebooks                              <- Jupyter Notebooks (giữ nguyên output)
│   │   ├── 01_eda.ipynb                       <- Khám phá dữ liệu, mất cân bằng lớp & outlier
│   │   ├── 02_preprocessing.ipynb             <- Lọc outlier, chia Train/Test & chống Data Leakage
│   │   ├── 03_train_compare_4models.ipynb     <- So sánh 4 thuật toán bằng 5-Fold Stratified CV
│   │   └── 04_tuning_and_export.ipynb         <- Tuning XGBoost, Feature Importance, Threshold & TreeSHAP
│   ├── tests                                  <- Kiểm thử tự động
│   │   └── test_api.py                        <- Test các endpoint FastAPI bằng pytest
│   ├── web                                    <- Giao diện Web (React + Vite + Tailwind CSS)
│   │   ├── index.html                         <- Trang HTML gốc
│   │   ├── package.json                       <- Khai báo thư viện & script Frontend
│   │   ├── vite.config.js                     <- Cấu hình build Vite
│   │   └── src                                <- Mã nguồn giao diện
│   │       ├── App.jsx                        <- Form thẩm định hồ sơ & chọn ngưỡng duyệt
│   │       ├── index.css                      <- Style chung (Liquid Glass)
│   │       ├── main.jsx                       <- Điểm khởi chạy ứng dụng React
│   │       └── components                     <- Các thành phần giao diện con
│   │           ├── DatasetTab.jsx             <- Tab thông tin bộ dữ liệu & quy trình xử lý
│   │           ├── IosToggle.jsx              <- Nút gạt so sánh 4 mô hình
│   │           ├── ModelsTab.jsx              <- Tab bảng hiệu năng, Confusion Matrix & Top 10 Feature
│   │           └── ResultCard3D.jsx           <- Thẻ kết quả 3D, so sánh 4 mô hình & TreeSHAP
│   ├── .gitignore                             <- Loại trừ file tạm/môi trường khi đẩy lên GitHub
│   ├── Dockerfile                             <- Đóng gói Backend API để deploy (Render)
│   ├── Loan_Classification_Notebooks.pdf      <- Bản PDF tổng hợp Code & Output của 4 notebooks
│   ├── requirements.txt                       <- Danh sách thư viện Python ghim cứng phiên bản (==)
│   └── README.md                              <- Tài liệu hướng dẫn tổng quan dự án
```

> **Note:** Các thư mục môi trường cục bộ như `.venv/`, `web/node_modules/`, `__pycache__/` và file biến môi trường `.env` (nếu có) không được đưa lên GitHub vì đã nằm trong danh sách loại trừ của `.gitignore`. Nếu triển khai Frontend tách rời (ví dụ trên Vercel), cấu hình biến môi trường `VITE_API_URL` trỏ về URL Backend đang chạy (mặc định local là `http://localhost:8000`).

---

## Model Evaluation Summary (8.999 Test Samples)

| Thuật toán | Accuracy | Precision | Recall | F1-score | ROC-AUC | Dung lượng |
|---|---:|---:|---:|---:|---:|---:|
| **XGBoost (Best Model)** | **93.82%** | **89.15%** | **82.20%** | **85.54%** | **97.92%** | 1,281.1 KB |
| Random Forest | 92.60% | 88.09% | 77.05% | 82.21% | 97.45% | 36,843.0 KB |
| SVM (`LinearSVC` + Calibrated) | 89.64% | 78.47% | 73.65% | 75.98% | 95.21% | 11.7 KB |
| Logistic Regression | 89.61% | 78.38% | 73.60% | 75.91% | 95.21% | 5.2 KB |

---

## How to Run

### 1. Chạy Backend REST API (FastAPI)
```bash
uvicorn api.main:app --reload --port 8000
```
- Swagger UI: `http://localhost:8000/docs`
- Endpoints: `GET /health`, `GET /models`, `POST /predict`, `POST /predict/compare`

### 2. Chạy kiểm thử tự động (`pytest`)
```bash
pytest tests/test_api.py -v
```

### 3. Chạy Frontend Web UI (`React + Vite`)
```bash
cd web
npm install
npm run dev
```

### 4. Chạy bằng Docker (Backend API)
```bash
docker build -t loan-risk-api .
docker run -p 7860:7860 loan-risk-api
```
