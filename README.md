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
├── Machine Learning <- Thư mục gốc của dự án
│   ├── api <- Chứa mã nguồn FastAPI phục vụ REST API và suy luận mô hình
│   │   ├── __init__.py <- Đánh dấu package Python cho thư mục api
│   │   ├── main.py <- Khởi tạo FastAPI, lifespan nạp model, cấu hình CORS và các endpoint (/health, /models, /predict, /predict/compare)
│   │   ├── predictor.py <- ModelRegistry nạp 4 file .joblib vào RAM, dự đoán và tính TreeSHAP (pred_contribs=True)
│   │   └── schemas.py <- Pydantic validation (chặn lãi suất 0-20%, tuổi 18-100, credit_score 300-850) và quy đổi VND -> USD
│   ├── data <- Chứa dữ liệu thô và dữ liệu đã xử lý
│   │   ├── processed <- Tập train.csv (80% = 35.994 dòng) và test.csv (20% = 8.999 dòng) chia theo stratify=y
│   │   └── raw <- Dữ liệu gốc bất biến loan_data.csv (45.000 dòng) tải từ Kaggle
│   ├── models <- Lưu các Model Artifacts (.joblib) và chỉ số đánh giá sau huấn luyện
│   │   ├── logistic_regression.joblib <- Pipeline tiền xử lý + Logistic Regression
│   │   ├── svm.joblib <- Pipeline tiền xử lý + LinearSVC (CalibratedClassifierCV)
│   │   ├── random_forest.joblib <- Pipeline tiền xử lý + Random Forest
│   │   ├── xgboost.joblib <- Best Model (Pipeline tiền xử lý + XGBoost đã tuning)
│   │   └── metadata.json <- Tổng hợp Accuracy, Precision, Recall, F1, ROC-AUC và Confusion Matrix của 4 mô hình
│   ├── notebooks <- Toàn bộ Jupyter Notebooks (đã giữ nguyên output thực thi)
│   │   ├── 01_eda.ipynb <- Khám phá dữ liệu, kiểm tra mất cân bằng lớp (~78%/22%), outlier và phân bố đặc trưng
│   │   ├── 02_preprocessing.ipynb <- Lọc 7 outlier tuổi > 100, chia Train/Test trước khi Scale/OneHot để chống Data Leakage
│   │   ├── 03_train_compare_4models.ipynb <- So sánh 4 thuật toán bằng 5-Fold Stratified Cross-Validation
│   │   └── 04_tuning_and_export.ipynb <- Tuning XGBoost, Confusion Matrix, ROC Curve, Top 10 Feature Importance, Threshold Tuning & TreeSHAP
│   ├── tests <- Chứa các bài kiểm thử tự động cho API
│   │   └── test_api.py <- Kiểm thử các endpoint (/health, /models, /predict, /predict/compare, lỗi 422) bằng pytest & httpx
│   ├── web <- Giao diện người dùng xây dựng bằng React + Vite + Tailwind CSS
│   │   ├── index.html <- Trang HTML gốc
│   │   ├── package.json <- Khai báo thư viện và script build/dev của Frontend
│   │   ├── vite.config.js <- Cấu hình bundler Vite
│   │   └── src <- Mã nguồn giao diện (App.jsx, index.css, ResultCard3D.jsx, ModelsTab.jsx, DatasetTab.jsx, IosToggle.jsx)
│   ├── .gitignore <- Danh sách file/thư mục bỏ qua khi đẩy lên GitHub (.venv, node_modules, __pycache__, .env...)
│   ├── Dockerfile <- Đóng gói API FastAPI trên nền python:3.14-slim để triển khai lên Render / Hugging Face
│   ├── Loan_Classification_Notebooks.pdf <- Bản in PDF tổng hợp toàn bộ Code và Output của cả 4 Jupyter Notebooks
│   ├── requirements.txt <- Danh sách thư viện Python được ghim cứng phiên bản (==) khớp với môi trường đã chạy
│   └── README.md <- Tài liệu hướng dẫn tổng quan cho dự án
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
