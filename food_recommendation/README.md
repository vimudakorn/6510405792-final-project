# KU Food Recommendation System

A production-ready FastAPI-based recommendation system using LightFM for hybrid collaborative filtering. The system provides menu and restaurant recommendations with support for cold-start scenarios and extensible architecture for future recommendation types.

## Table of Contents

- [Overview](#overview)
- [Project Structure](#project-structure)
- [Installation](#installation)
- [Quick Start](#quick-start)
- [Architecture](#architecture)
- [Development Workflow](#development-workflow)
- [System Flows](#system-flows)
- [API Documentation](#api-documentation)
- [Data Schema](#data-schema)
- [Extending the System](#extending-the-system)
- [Best Practices](#best-practices)
- [Testing](#testing)
- [Troubleshooting](#troubleshooting)

## Overview

This recommendation system implements a hybrid collaborative filtering approach using LightFM, which combines:

- **Collaborative Filtering**: Learns from user-item interactions
- **Content-Based Features**: Uses user demographics and item attributes
- **Cold-Start Handling**: Provides recommendations for new users/items

### Key Features

- 🚀 **FastAPI-based REST API** for easy integration
- 🎯 **Multiple Recommendation Types** (Menu, Restaurant, extensible)
- 🔄 **Model Training API** for retraining with new data
- 📊 **Model Evaluation** with precision, recall, and AUC metrics
- 🧊 **Cold-Start Support** for new users without interaction history
- 🏗️ **Extensible Architecture** for adding new recommendation types
- 📝 **Type-Safe API** using Pydantic models

## Project Structure

```
ku-food-recommendation/
├── app/                          # Application code
│   ├── __init__.py
│   ├── main.py                   # FastAPI application entry point
│   ├── config.py                 # Configuration settings
│   ├── models/                   # Pydantic models
│   │   ├── __init__.py
│   │   ├── recommendation.py     # API request/response models
│   │   └── data.py               # Internal data models
│   ├── services/                 # Business logic services
│   │   ├── __init__.py
│   │   ├── base_recommender.py  # Abstract base class
│   │   ├── menu_recommender.py  # Menu recommendation service
│   │   ├── restaurant_recommender.py  # Restaurant recommendation service
│   │   └── model_trainer.py      # Model training service
│   ├── core/                     # Core modules
│   │   ├── __init__.py
│   │   ├── model_manager.py      # Model loading/saving
│   │   ├── data_loader.py        # Data loading and preprocessing
│   │   └── lightfm_wrapper.py    # LightFM operations wrapper
│   ├── api/                      # API layer
│   │   ├── __init__.py
│   │   ├── dependencies.py       # Shared dependencies
│   │   └── routes/               # API route handlers
│   │       ├── __init__.py
│   │       ├── recommendations.py # Recommendation endpoints
│   │       └── training.py       # Training endpoints
│   └── utils/                    # Utility functions
│       ├── __init__.py
│       └── feature_engineering.py # Feature preprocessing
├── data/
│   ├── ingested/                 # Ingested parquet datasets (timestamped snapshots)
│   │   ├── <timestamp>/         # Dataset snapshots organized by timestamp
│   │   │   ├── raw_orders_*.parquet
│   │   │   ├── raw_order_items_*.parquet
│   │   │   ├── raw_users_*.parquet
│   │   │   ├── raw_menus_*.parquet
│   │   │   └── raw_stores_*.parquet
│   │   └── datasets.json         # Manifest tracking dataset completeness
│   ├── processed/                # Processed data (if needed)
│   └── archive/                  # Archived legacy data (for reference only)
│       └── raw/                  # Legacy CSV files (deprecated)
├── models/                       # Saved trained models
│   ├── menu_model.pkl
│   └── restaurant_model.pkl
├── notebooks/                    # Jupyter notebooks for experimentation
│   └── main.ipynb
├── tests/                        # Test files
│   ├── __init__.py
│   ├── test_recommendations.py
│   └── test_training.py
├── requirements.txt              # Python dependencies
├── docker-compose.yml            # Docker Compose configuration
├── .dockerignore                 # Docker ignore rules
├── docker/                       # Dockerfiles
│   ├── dev/
│   │   └── Dockerfile            # Development Dockerfile
│   └── prod/
│       └── Dockerfile            # Production Dockerfile
├── .env.example                  # Environment variables template
├── .gitignore                    # Git ignore rules
└── README.md                     # This file
```

## Installation

### Prerequisites

- Python 3.10 or higher
- pip (Python package manager)
- Docker and Docker Compose (for Docker setup)

### Option 1: Local Installation (Without Docker)

#### Step 1: Clone the Repository

```bash
git clone <repository-url>
cd ku-food-recommendation
```

#### Step 2: Create Virtual Environment

```bash
# Create virtual environment
python -m venv venv

# Activate virtual environment
# On macOS/Linux:
source venv/bin/activate
# On Windows:
venv\Scripts\activate
```

#### Step 3: Install Dependencies

```bash
pip install -r requirements.txt
```

#### Step 4: Configure Environment Variables (Optional)

Create a `.env` file from the template:

```bash
cp .env.example .env
```

Edit `.env` to customize settings if needed. Default values work for most cases.

### Option 2: Docker Installation (Recommended for Development)

#### Step 1: Clone the Repository

```bash
git clone <repository-url>
cd ku-food-recommendation
```

#### Step 2: Configure Environment Variables (Optional)

Create a `.env` file from the template:

```bash
cp .env.example .env
```

Edit `.env` to customize settings if needed.

#### Step 3: Build and Start Docker Container

```bash
# Build the Docker image
docker-compose build

# Start the container
docker-compose up

# Or run in detached mode (background)
docker-compose up -d
```

The API will be available at `http://localhost:8000`

#### Step 4: View Logs

```bash
# View logs
docker-compose logs -f

# View logs for specific service
docker-compose logs -f api
```

#### Step 5: Stop Container

```bash
# Stop container
docker-compose down

# Stop and remove volumes
docker-compose down -v
```

## Quick Start

### Option 1: Using Docker (Recommended)

```bash
# Build and start container
docker-compose up --build

# The API will be available at http://localhost:8000
```

### Option 2: Local Installation

```bash
# Activate virtual environment
source venv/bin/activate  # or venv\Scripts\activate on Windows

# Start the API server
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Or using Python
python -m app.main
```

The server will start at `http://localhost:8000`

### 2. Verify Installation

Check that the API is running:

```bash
# Health check
curl http://localhost:8000/health

# Root endpoint (shows available endpoints)
curl http://localhost:8000/
```

Expected response:

```json
{
  "message": "KU Food Recommendation API",
  "version": "1.0.0",
  "docs": "/docs",
  "endpoints": {
    "menu_recommendations": "/recommendations/menu/{profile_id}",
    "restaurant_recommendations": "/recommendations/restaurant/{profile_id}",
    "train_menu": "/train/menu",
    "train_restaurant": "/train/restaurant",
    "upload_dataset": "/api/v1/data/upload",
    "upload_dataset_batch": "/api/v1/data/upload/batch"
  }
}
```

### 3. Access API Documentation

- **Swagger UI**: http://localhost:8000/docs (Interactive API explorer)
- **ReDoc**: http://localhost:8000/redoc (Alternative documentation)

### 4. Upload Dataset and Train Model

Before getting recommendations, you need to upload dataset files and train a model:

**Option A: Upload dataset files first, then train**

```bash
# Upload dataset files (5 parquet files with same timestamp)
curl -X POST "http://localhost:8000/api/v1/data/upload/batch" \
  -F "file=@raw_orders_20260128_120000.parquet" \
  -F "file=@raw_order_items_20260128_120000.parquet" \
  -F "file=@raw_users_20260128_120000.parquet" \
  -F "file=@raw_menus_20260128_120000.parquet" \
  -F "file=@raw_stores_20260128_120000.parquet" \
  -F "auto_train=true"

# Or train manually after upload
curl -X POST "http://localhost:8000/train/menu" \
  -H "Content-Type: application/json" \
  -d '{
    "epochs": 30,
    "loss": "warp",
    "learning_rate": 0.05,
    "num_components": 20,
    "num_threads": 4,
    "evaluate": true
  }'
```

**Option B: Single file upload (Go service integration)**

```bash
# Upload one file at a time (auto_train triggers when all 5 files complete)
curl -X POST "http://localhost:8000/api/v1/data/upload" \
  -F "file=@raw_orders_20260128_120000.parquet" \
  -H "X-Auto-Train: true"
```

### 5. Get Recommendations

```bash
# Menu recommendations (age, hour, gender are required)
curl "http://localhost:8000/recommendations/menu/a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11?age=25&hour=12&gender=male&k=5&exclude_ordered=true"

# Restaurant recommendations (age, hour, gender are required)
curl "http://localhost:8000/recommendations/restaurant/a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11?age=25&hour=12&gender=male&k=5&exclude_ordered=true"
```

## Getting Started for New Developers

### First-Time Setup Checklist

1. ✅ **Clone the repository**

   ```bash
   git clone <repository-url>
   cd ku-food-recommendation
   ```

2. ✅ **Set up environment**

   ```bash
   # Create virtual environment
   python -m venv venv
   source venv/bin/activate  # or venv\Scripts\activate on Windows

   # Install dependencies
   pip install -r requirements.txt

   # Copy environment template
   cp .env.example .env
   ```

3. ✅ **Start the server**

   ```bash
   # Using Docker (recommended)
   docker-compose up --build

   # Or locally
   uvicorn app.main:app --reload
   ```

4. ✅ **Verify installation**

   ```bash
   curl http://localhost:8000/health
   curl http://localhost:8000/
   ```

5. ✅ **Upload sample dataset** (if available)

   ```bash
   # Upload dataset files via API
   curl -X POST "http://localhost:8000/api/v1/data/upload/batch" \
     -F "file=@raw_orders_20260128_120000.parquet" \
     -F "file=@raw_order_items_20260128_120000.parquet" \
     -F "file=@raw_users_20260128_120000.parquet" \
     -F "file=@raw_menus_20260128_120000.parquet" \
     -F "file=@raw_stores_20260128_120000.parquet" \
     -F "auto_train=true"
   ```

6. ✅ **Test recommendations**
   ```bash
   curl "http://localhost:8000/recommendations/menu/a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11?age=25&hour=12&gender=male&k=5"
   ```

### Understanding the Project Structure

- **`app/`**: Main application code
  - `api/routes/`: API endpoints (recommendations, training, data upload)
  - `services/`: Business logic (recommenders, model trainer)
  - `core/`: Core functionality (data loader, model manager, LightFM wrapper)
  - `models/`: Pydantic models for API validation
  - `utils/`: Utility functions (feature engineering)

- **`data/`**: Data storage
  - `ingested/`: Parquet datasets uploaded via API (production data)
  - `processed/`: Processed/intermediate data (if needed)
  - `archive/`: Legacy CSV files (deprecated, for reference only)

- **`models/`**: Trained model files (`.pkl` files)

- **`docker/`**: Dockerfiles for development and production

### Common Development Tasks

#### Retraining Models with New Data

```bash
# 1. Upload new dataset
curl -X POST "http://localhost:8000/api/v1/data/upload/batch" \
  -F "file=@raw_orders_<timestamp>.parquet" \
  -F "file=@raw_order_items_<timestamp>.parquet" \
  -F "file=@raw_users_<timestamp>.parquet" \
  -F "file=@raw_menus_<timestamp>.parquet" \
  -F "file=@raw_stores_<timestamp>.parquet" \
  -F "auto_train=true"

# 2. Or train manually
curl -X POST "http://localhost:8000/train/menu" \
  -H "Content-Type: application/json" \
  -d '{"epochs": 30, "evaluate": true}'
```

#### Checking Dataset Status

```bash
# Check manifest file
cat data/ingested/datasets.json

# List ingested datasets
ls -la data/ingested/
```

#### Viewing Logs

```bash
# Docker logs
docker-compose logs -f api

# Or check application logs (if configured)
tail -f logs/app.log
```

#### Testing API Endpoints

Use Swagger UI at `http://localhost:8000/docs` for interactive testing, or use curl commands as shown in examples above.

## Architecture

### Layered Architecture

The system follows a layered architecture pattern:

```
┌─────────────────────────────────────────┐
│         API Layer (FastAPI)             │
│  - Request/Response handling              │
│  - Input validation                      │
│  - Error handling                        │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│       Service Layer                     │
│  - Business logic                       │
│  - Recommendation algorithms            │
│  - Model training orchestration         │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│         Core Layer                      │
│  - Model management                     │
│  - Data loading/preprocessing           │
│  - LightFM wrapper                      │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│         Data Layer                      │
│  - Parquet dataset ingestion            │
│  - Data transformation                  │
│  - Feature engineering                  │
└─────────────────────────────────────────┘
```

### Component Responsibilities

#### API Layer (`app/api/`)

- **Purpose**: Handle HTTP requests and responses
- **Responsibilities**:
  - Route incoming requests to appropriate services
  - Validate input using Pydantic models
  - Format responses
  - Handle errors and return appropriate HTTP status codes

#### Service Layer (`app/services/`)

- **Purpose**: Implement business logic
- **Components**:
  - `BaseRecommender`: Abstract base class defining recommender interface
  - `MenuRecommender`: Menu-specific recommendation logic
  - `RestaurantRecommender`: Restaurant-specific recommendation logic
  - `ModelTrainer`: Orchestrates model training and evaluation

#### Core Layer (`app/core/`)

- **Purpose**: Provide core functionality for model and data management
- **Components**:
  - `ModelManager`: Handles model serialization/deserialization
  - `DataLoader`: Loads and preprocesses parquet data from ingested snapshots
  - `LightFMWrapper`: Wraps LightFM operations for consistent interface

#### Data Layer (`data/`)

- **Purpose**: Store ingested datasets and processed data
- **Structure**:
  - `ingested/`: Parquet dataset snapshots organized by timestamp, managed via manifest
  - `processed/`: Preprocessed data (if needed)
  - `archive/`: Legacy data kept for reference (deprecated)

## Development Workflow

### 1. Local Development Setup (Without Docker)

```bash
# 1. Clone and setup
git clone <repo>
cd ku-food-recommendation
python -m venv venv
source venv/bin/activate  # or venv\Scripts\activate on Windows
pip install -r requirements.txt

# 2. Start development server with auto-reload
uvicorn app.main:app --reload

# 3. Make changes and test
# Server automatically reloads on file changes
```

### 2. Docker Development Setup (Recommended)

Docker setup provides a consistent development environment and handles all dependencies automatically.

#### Initial Setup

```bash
# 1. Clone repository
git clone <repo>
cd ku-food-recommendation

# 2. Create .env file (optional)
cp .env.example .env

# 3. Build Docker image
docker-compose build

# 4. Start container
docker-compose up
```

#### Development Workflow with Docker

```bash
# Start container in background
docker-compose up -d

# View logs (follow mode)
docker-compose logs -f api

# Execute commands in container
docker-compose exec api bash

# Rebuild after dependency changes
docker-compose build --no-cache

# Restart container
docker-compose restart

# Stop container
docker-compose down
```

#### Hot Reload with Docker

The development Dockerfile is configured with hot reload enabled. Any changes to files in the `app/` directory will automatically trigger a server restart:

```bash
# Files are mounted as volumes, so changes are reflected immediately
# No need to rebuild or restart container
```

**Volume Mounts:**

- `./app` → `/app/app` (application code - hot reload)
- `./data` → `/app/data` (data files)
- `./models` → `/app/models` (trained models)

#### Accessing the API

- **API**: http://localhost:8000
- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

#### Training Models in Docker

```bash
# Train menu model
curl -X POST "http://localhost:8000/train/menu" \
  -H "Content-Type: application/json" \
  -d '{
    "epochs": 30,
    "loss": "warp",
    "learning_rate": 0.05,
    "num_components": 20,
    "num_threads": 4,
    "evaluate": true
  }'

# Models will be saved to ./models/ directory (persisted on host)
```

#### Debugging in Docker

```bash
# Access container shell
docker-compose exec api bash

# View container logs
docker-compose logs api

# Check container status
docker-compose ps

# Inspect container
docker-compose exec api python -c "import app; print(app.__file__)"
```

#### Docker Compose Commands Reference

```bash
# Build images
docker-compose build

# Build without cache
docker-compose build --no-cache

# Start services
docker-compose up

# Start in detached mode
docker-compose up -d

# Stop services
docker-compose down

# Stop and remove volumes
docker-compose down -v

# View logs
docker-compose logs -f

# Restart services
docker-compose restart

# Execute command in container
docker-compose exec api <command>

# Scale services (if needed)
docker-compose up --scale api=2
```

#### Production Build (Optional)

To build a production-optimized image:

```bash
# Build production image
docker build -f docker/prod/Dockerfile -t ku-food-recommendation:prod .

# Run production container
docker run -d \
  -p 8000:8000 \
  -v $(pwd)/data:/app/data:ro \
  -v $(pwd)/models:/app/models \
  --name ku-food-api \
  ku-food-recommendation:prod
```

**Production Features:**

- Multi-stage build for smaller image size
- Non-root user for security
- Health checks enabled
- Multiple workers (4 workers)
- Optimized for performance

### 2. Adding New Features

#### Adding a New Recommendation Type

1. **Create Recommender Class**

   ```python
   # app/services/drink_recommender.py
   from app.services.base_recommender import BaseRecommender

   class DrinkRecommender(BaseRecommender):
       def __init__(self):
           super().__init__(model_name="drink")
           # Initialize data loaders

       def prepare_features(self):
           # Implement feature preparation
           pass

       def get_item_features_list(self):
           # Return drink features
           pass

       def get_user_features_list(self):
           # Return user features
           pass
   ```

2. **Add API Endpoint**

   ```python
   # app/api/routes/recommendations.py
   @router.get("/drink/{user_id}")
   async def get_drink_recommendations(...):
       # Implementation
   ```

3. **Add Training Endpoint**
   ```python
   # app/api/routes/training.py
   @router.post("/drink")
   async def train_drink_model(...):
       # Implementation
   ```

### 3. Code Quality

```bash
# Format code
black app/

# Sort imports
isort app/

# Type checking (if using mypy)
mypy app/

# Linting
flake8 app/
```

### 4. Testing

```bash
# Run all tests
pytest tests/

# Run with coverage
pytest --cov=app tests/

# Run specific test file
pytest tests/test_recommendations.py
```

## System Flows

### 1. Recommendation Flow

```mermaid
sequenceDiagram
    participant Client
    participant API as API Route
    participant Service as Recommender Service
    participant Core as Core Layer
    participant Model as LightFM Model

    Client->>API: GET /recommendations/menu/{user_id}
    API->>API: Validate request
    API->>Service: Check if model loaded
    alt Model not loaded
        Service->>Core: Load model from disk
        Core-->>Service: Model loaded
    end
    API->>Service: recommend(user_id, k)
    Service->>Service: Get user's ordered items
    Service->>Core: Predict scores for all items
    Core->>Model: model.predict(user_id, items)
    Model-->>Core: Scores array
    Core->>Core: Exclude ordered items
    Core->>Core: Get top-k items
    Core-->>Service: Recommended item IDs
    Service-->>API: Recommendations list
    API-->>Client: JSON response
```

**Detailed Steps:**

1. **Request Reception**: API route receives GET request with `user_id` and optional parameters
2. **Model Loading**: If model not in memory, load from disk using `ModelManager`
3. **User Validation**: Check if user exists in dataset
4. **Cold Start Handling**: If new user, use cold-start recommendation strategy
5. **Feature Retrieval**: Get user and item features from pre-built matrices
6. **Prediction**: Use LightFM model to predict scores for all items
7. **Filtering**: Exclude items user has already ordered (if `exclude_ordered=true`)
8. **Ranking**: Sort items by predicted scores and select top-k
9. **Response**: Return list of recommended item IDs

### 2. Training Flow

```mermaid
sequenceDiagram
    participant Client
    participant API as Training Route
    participant Trainer as Model Trainer
    participant Service as Recommender Service
    participant DataLoader as Data Loader
    participant LightFM as LightFM Model

    Client->>API: POST /train/menu
    API->>API: Validate request body
    API->>Trainer: train_menu_model(params)
    Trainer->>Service: Initialize MenuRecommender
    Trainer->>Service: train(epochs, loss, ...)
    Service->>DataLoader: Load all data files
    DataLoader-->>Service: interactions_df, menu_df, users_df
    Service->>DataLoader: Filter valid items
    Service->>DataLoader: Build interaction matrix
    Service->>Service: Setup LightFM dataset
    Service->>Service: Prepare user/item features
    Service->>LightFM: Create model
    Service->>LightFM: model.fit(interactions, features)
    LightFM-->>Service: Trained model
    Service->>Service: Save model to disk
    alt evaluate=true
        Trainer->>Service: Evaluate model
        Service->>LightFM: Calculate precision, recall, AUC
        LightFM-->>Service: Metrics
    end
    Trainer-->>API: Training result + metrics
    API-->>Client: JSON response
```

**Detailed Steps:**

1. **Request Reception**: API receives POST request with training parameters
2. **Service Initialization**: Create recommender service instance
3. **Data Loading**: Load parquet datasets from ingested snapshots (latest complete dataset by default)
4. **Data Preprocessing**:
   - Filter interactions to include only valid items
   - Create user/item mappings
   - Build sparse interaction matrix
5. **Feature Engineering**:
   - Extract user features (age group, gender, job)
   - Extract item features (category, store_category, store_rating)
   - Build feature matrices
6. **Dataset Setup**: Create LightFM Dataset and fit with IDs and features
7. **Model Creation**: Initialize LightFM model with specified parameters
8. **Training**: Fit model on interaction matrix with features
9. **Model Persistence**: Save trained model, dataset, and metadata to disk
10. **Evaluation** (optional): Calculate precision@k, recall@k, and AUC metrics
11. **Response**: Return training status and metrics

### 3. Data Flow

```mermaid
graph TD
    A[Parquet Files Upload] -->|API Upload| B[Ingested Datasets]
    B -->|Manifest Tracking| C[Latest Complete Dataset]
    C -->|Load| D[DataLoader]
    D -->|Build Interactions| E[Orders + Order Items]
    D -->|Build Features| F[Menus + Stores]
    D -->|Process Users| G[Users with Demographics]
    E -->|Filter| H[Valid Interactions]
    H -->|Build Matrix| I[Interaction Matrix]
    G -->|Extract| J[User Features]
    F -->|Extract| K[Item Features]
    J -->|Build| L[User Features Matrix]
    K -->|Build| M[Item Features Matrix]
    I -->|Train| N[LightFM Model]
    L -->|Train| N
    M -->|Train| N
    N -->|Save| O[Model File .pkl]
    O -->|Load| P[Model Manager]
    P -->|Use| Q[Recommendations]
```

**Data Processing Pipeline:**

1. **Data Ingestion**: Parquet files uploaded via API (`/api/v1/data/upload` or `/upload/batch`)
   - Files are stored in `data/ingested/<timestamp>/` with naming pattern: `raw_<type>_<timestamp>.parquet`
   - Required types: `orders`, `order_items`, `users`, `menus`, `stores`
   - Dataset completeness tracked via `datasets.json` manifest
   - System automatically uses latest complete snapshot for training

2. **Data Loading** (`DataLoader.load_all()`):
   - Loads parquet files from ingested snapshots (latest complete dataset by default)
   - Builds interactions from `orders` and `order_items` tables
   - Constructs menu features from `menus` and `stores` tables
   - Processes user features from `users` table with age groups and budget tiers

3. **Data Filtering**:
   - Filter interactions to include only items with features
   - Filter users to include only those with interactions

4. **Matrix Construction**:
   - **Interaction Matrix**: Sparse matrix (users × items) with ratings
   - **User Features Matrix**: Sparse matrix (users × features)
   - **Item Features Matrix**: Sparse matrix (items × features)

5. **Model Training**: Use matrices to train LightFM model

6. **Model Storage**: Serialize model, dataset, and metadata to pickle file

### 4. Cold-Start Flow

```mermaid
graph TD
    A[New User Request] -->|Check| B{User in Dataset?}
    B -->|Yes| C[Use Trained Model]
    B -->|No| D[Cold Start Strategy]
    D -->|Get User Info| E[User Demographics]
    E -->|Map to Rules| F[Category Preferences]
    F -->|Filter Items| G[Eligible Items]
    G -->|Rank by| H[Rating/Features]
    H -->|Select Top-k| I[Recommendations]
    C -->|Predict| J[Model Scores]
    J -->|Rank| I
```

**Cold-Start Strategy:**

1. **Detection**: Identify new users not in training data
2. **User Classification**: Use demographics (age group, gender, job) to classify user
3. **Rule-Based Selection**: Apply predefined rules based on user class:
   - New users (age 18-25): Popular items, low price
   - Regular users (age 26-35): Mid-range, diverse categories
   - VIP users (age 36+): High-rated, premium items
4. **Item Filtering**: Filter items by category preferences
5. **Ranking**: Sort by rating, popularity, or other heuristics
6. **Return**: Top-k recommendations

## API Documentation

### Recommendation Endpoints

#### GET `/recommendations/menu/{profile_id}`

Get menu recommendations for a user. Supports both personalized recommendations (for known users) and cold-start recommendations (for new users).

**Path Parameters:**

- `profile_id` (string/UUID): User profile ID (UUID format)

**Query Parameters (Required):**

- `age` (int, 0-120): User age in years (converted to age_group internally)
- `hour` (int, 0-23): Current hour of day (converted to preferred_time internally)
- `gender` (string): User gender (`male` or `female`)

**Query Parameters (Optional):**

- `k` (int, default=5): Number of recommendations (1-50)
- `exclude_ordered` (bool, default=true): Exclude items user has already ordered
- `budget_level` (string, optional): Budget level for cold-start (`low`, `medium`, `high`)
- `candidate_menu_ids` (string, optional): Comma-separated menu IDs to restrict recommendations (e.g., "2001,2002,2003")

**Response:**

```json
{
  "profile_id": "a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11",
  "recommendations": [2002, 2010, 2005, 2009, 2018],
  "k": 5,
  "model_type": "menu"
}
```

**Error Responses:**

- `503`: Model not trained
- `500`: Internal server error
- `422`: Missing required parameters (age, hour, gender)
- Falls back to cold-start recommendations if user not found in training data

**Example:**

```bash
curl "http://localhost:8000/recommendations/menu/a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11?age=25&hour=12&gender=male&k=5&exclude_ordered=true"
```

#### GET `/recommendations/restaurant/{profile_id}`

Get restaurant recommendations for a user. Same structure as menu endpoint.

**Path Parameters:**

- `profile_id` (string/UUID): User profile ID (UUID format)

**Query Parameters (Required):**

- `age` (int, 0-120): User age in years
- `hour` (int, 0-23): Current hour of day
- `gender` (string): User gender (`male` or `female`)

**Query Parameters (Optional):**

- `k` (int, default=5): Number of recommendations (1-50)
- `exclude_ordered` (bool, default=true): Exclude restaurants user has already ordered from
- `budget_level` (string, optional): Budget level for cold-start (`low`, `medium`, `high`)
- `candidate_store_ids` (string, optional): Comma-separated store IDs to restrict recommendations (e.g., "101,102,103")

**Example:**

```bash
curl "http://localhost:8000/recommendations/restaurant/a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11?age=25&hour=12&gender=male&k=5&exclude_ordered=true"
```

### Training Endpoints

#### POST `/train/menu`

Train the menu recommendation model.

**Request Body:**

```json
{
  "epochs": 30,
  "loss": "warp",
  "learning_rate": 0.05,
  "num_components": 20,
  "num_threads": 4,
  "evaluate": true
}
```

**Parameters:**

- `epochs` (int, 1-200): Number of training epochs
- `loss` (str): Loss function - "warp", "bpr", or "logistic"
- `learning_rate` (float, 0.001-1.0): Learning rate
- `num_components` (int, 1-100): Number of latent components
- `num_threads` (int, 1-16): Number of threads for training
- `evaluate` (bool): Whether to evaluate model after training

**Response:**

```json
{
  "status": "success",
  "model_name": "menu",
  "message": "Menu model trained successfully",
  "metadata": {
    "epochs": 30,
    "loss": "warp",
    "learning_rate": 0.05,
    "num_components": 20
  },
  "metrics": {
    "precision@5": 0.66,
    "recall@5": 0.93,
    "auc": 0.85
  }
}
```

#### POST `/train/restaurant`

Train the restaurant recommendation model. Same structure as menu training.

### Data Ingestion Endpoints

#### POST `/api/v1/data/upload`

Upload a single parquet dataset file. This endpoint is designed for Go service integration where files are uploaded sequentially.

**Request:**

- `file` (multipart/form-data): Parquet file with naming pattern `raw_<type>_<YYYYMMDD_HHMMSS>.parquet`
- `auto_train` (query param, optional): Whether to trigger training when dataset is complete (default: `true`)
- `X-Auto-Train` (header, optional): Alternative way to specify auto_train (`true`/`false`)

**Valid dataset types:**

- `orders`
- `order_items`
- `users`
- `menus`
- `stores`

**Example:**

```bash
curl -X POST "http://localhost:8000/api/v1/data/upload" \
  -F "file=@raw_orders_20260128_120000.parquet" \
  -H "X-Auto-Train: true"
```

**Response:**

```json
{
  "status": "ok",
  "dataset_timestamp": "20260128_120000",
  "received_type": "orders",
  "missing_types": ["order_items", "users", "menus", "stores"],
  "auto_train": true,
  "triggered_train": false
}
```

**Notes:**

- All 5 files must share the same timestamp
- System automatically deletes older datasets when a new complete set is uploaded
- Training is triggered automatically when all 5 files are received (if `auto_train=true`)

#### POST `/api/v1/data/upload/batch`

Upload a complete dataset in a single request (recommended for Go integration).

**Request:**

- `file` (multipart/form-data, multiple): 5 parquet files with same timestamp
- `auto_train` (query param, optional): Whether to trigger training immediately (default: `true`)
- `X-Auto-Train` (header, optional): Alternative way to specify auto_train

**Example:**

```bash
curl -X POST "http://localhost:8000/api/v1/data/upload/batch" \
  -F "file=@raw_orders_20260128_120000.parquet" \
  -F "file=@raw_order_items_20260128_120000.parquet" \
  -F "file=@raw_users_20260128_120000.parquet" \
  -F "file=@raw_menus_20260128_120000.parquet" \
  -F "file=@raw_stores_20260128_120000.parquet" \
  -F "auto_train=true"
```

**Response:**

```json
{
  "status": "ok",
  "dataset_timestamp": "20260128_120000",
  "received_types": ["orders", "order_items", "users", "menus", "stores"],
  "missing_types": [],
  "auto_train": true,
  "triggered_train": true
}
```

**Error Responses:**

- `400`: Invalid filename format or missing files
- `400`: Files don't share the same timestamp
- `503`: Upload succeeded but training failed (only for batch upload with auto_train)

### Health Check Endpoints

#### GET `/`

Root endpoint with API information.

**Response:**

```json
{
  "message": "KU Food Recommendation API",
  "version": "1.0.0",
  "docs": "/docs",
  "endpoints": {
    "menu_recommendations": "/recommendations/menu/{profile_id}",
    "restaurant_recommendations": "/recommendations/restaurant/{profile_id}",
    "train_menu": "/train/menu",
    "train_restaurant": "/train/restaurant",
    "upload_dataset": "/api/v1/data/upload",
    "upload_dataset_batch": "/api/v1/data/upload/batch"
  }
}
```

#### GET `/health`

Health check endpoint.

**Response:**

```json
{
  "status": "healthy"
}
```

## Data Schema

ระบบใช้ **Parquet format** สำหรับ dataset ingestion โดยต้องอัปโหลด 5 ไฟล์ที่มี timestamp เดียวกัน:

**รูปแบบชื่อไฟล์**: `raw_<type>_<YYYYMMDD_HHMMSS>.parquet`

### raw*orders*\*.parquet

ข้อมูลออเดอร์ - ใช้สำหรับสร้าง interactions และคำนวณ budget_tier

| Column        | Type         | Description                              |
| ------------- | ------------ | ---------------------------------------- |
| `order_id`    | String/Int   | รหัสออเดอร์ (unique identifier)          |
| `user_id`     | UUID/String  | รหัสผู้ใช้ (จากตาราง profiles)           |
| `created_at`  | DateTime/Int | เวลาที่สร้างออเดอร์ (timestamp หรือ ISO) |
| `total_price` | Float        | ยอดรวมออเดอร์ (ใช้คำนวณ budget_tier)     |

**Note**: `created_at` สามารถเป็น epoch milliseconds (int) หรือ ISO datetime string

### raw*order_items*\*.parquet

รายการสินค้าในออเดอร์ - ใช้สำหรับสร้าง interactions ระหว่าง user กับ menu

| Column     | Type       | Description                         |
| ---------- | ---------- | ----------------------------------- |
| `order_id` | String/Int | รหัสออเดอร์ (Foreign Key to orders) |
| `menu_id`  | Int        | รหัสเมนู                            |
| `quantity` | Int        | จำนวนที่สั่ง (ใช้เป็น weight)       |
| `price`    | Float      | ราคาต่อหน่วย (optional)             |

**Note**: ระบบจะ merge `orders` + `order_items` เพื่อสร้าง interactions อัตโนมัติ

### raw*users*\*.parquet

ข้อมูลผู้ใช้ - ใช้สำหรับ Cold Start และ feature engineering

| Column          | Type          | Description                                   |
| --------------- | ------------- | --------------------------------------------- |
| `user_id`       | UUID/String   | รหัสผู้ใช้ (unique identifier)                |
| `gender`        | String        | เพศ (male, female, etc.)                      |
| `date_of_birth` | Date/DateTime | วันเกิด (ใช้คำนวณอายุและ age_group อัตโนมัติ) |

**Note**:

- `age` และ `age_group` จะถูกคำนวณอัตโนมัติจาก `date_of_birth`
- `budget_tier` จะถูกคำนวณจากค่าเฉลี่ย `orders.total_price` ต่อ user

### raw*menus*\*.parquet

คุณสมบัติเมนู - ใช้สำหรับสร้าง menu features

| Column          | Type   | Description                         |
| --------------- | ------ | ----------------------------------- |
| `menu_id`       | Int    | รหัสเมนู (unique identifier)        |
| `store_id`      | Int    | รหัสร้านค้า (Foreign Key to stores) |
| `name`          | String | ชื่อเมนู                            |
| `category_name` | String | ประเภทอาหาร (เช่น Thai, Italian)    |
| `price`         | Float  | ราคา                                |

### raw*stores*\*.parquet

ข้อมูลร้านค้า - ใช้สำหรับสร้าง menu features และ Geo-Filter (future)

| Column      | Type  | Description                                 |
| ----------- | ----- | ------------------------------------------- |
| `store_id`  | Int   | รหัสร้านค้า (unique identifier)             |
| `rating`    | Float | คะแนนเฉลี่ยร้านค้า (0-5)                    |
| `latitude`  | Float | พิกัดละติจูด (optional, สำหรับ Geo-Filter)  |
| `longitude` | Float | พิกัดลองจิจูด (optional, สำหรับ Geo-Filter) |

**Note**: ระบบจะ merge `menus` + `stores` เพื่อสร้าง menu features อัตโนมัติ

### Dataset Manifest

ระบบจะ track dataset completeness ผ่าน `data/ingested/datasets.json`:

```json
{
  "datasets": {
    "20260128_120000": {
      "created_at": "2026-01-28T12:00:00Z",
      "updated_at": "2026-01-28T12:05:00Z",
      "train_triggered": true,
      "train_triggered_at": "2026-01-28T12:05:30Z",
      "files": {
        "orders": "raw_orders_20260128_120000.parquet",
        "order_items": "raw_order_items_20260128_120000.parquet",
        "users": "raw_users_20260128_120000.parquet",
        "menus": "raw_menus_20260128_120000.parquet",
        "stores": "raw_stores_20260128_120000.parquet"
      }
    }
  }
}
```

## Extending the System

### Adding a New Recommendation Type

The system is designed to be easily extensible. Follow these steps:

#### Step 1: Create Recommender Service

Create a new file `app/services/{type}_recommender.py`:

```python
from app.services.base_recommender import BaseRecommender
from app.core.data_loader import DataLoader
from typing import List, Tuple
from scipy.sparse import csr_matrix

class DrinkRecommender(BaseRecommender):
    def __init__(self):
        super().__init__(model_name="drink")
        self.data_loader = DataLoader()
        # Initialize your data structures

    def load_data(self):
        # Load your specific data files
        pass

    def get_item_features_list(self) -> List[Tuple[int, List[str]]]:
        # Return features for drinks
        # Format: [(item_id, [feature1, feature2, ...]), ...]
        pass

    def get_user_features_list(self) -> List[Tuple[int, List[str]]]:
        # Return user features (can reuse from base)
        pass

    def prepare_features(self) -> Tuple[csr_matrix, csr_matrix]:
        # Prepare and return user_features, item_features matrices
        pass

    def setup_dataset(self):
        # Setup LightFM dataset with your data
        pass

    def train(self, epochs=30, loss="warp", ...):
        # Implement training logic
        pass
```

#### Step 2: Add Training Method to ModelTrainer

In `app/services/model_trainer.py`:

```python
def train_drink_model(self, ...):
    """Train the drink recommendation model"""
    # Similar to train_menu_model
    pass
```

#### Step 3: Add API Endpoints

In `app/api/routes/recommendations.py`:

```python
@router.get("/drink/{user_id}", response_model=RecommendationResponse)
async def get_drink_recommendations(
    profile_id: str,  # UUID format
    k: int = Query(5, ge=1, le=50),
    exclude_ordered: bool = Query(True)
):
    # Implementation similar to menu recommendations
    pass
```

In `app/api/routes/training.py`:

```python
@router.post("/drink", response_model=TrainingResponse)
async def train_drink_model(request: TrainingRequest):
    # Implementation
    pass
```

#### Step 4: Update Configuration

In `app/config.py`:

```python
DRINK_MODEL_PATH: Path = MODELS_DIR / "drink_model.pkl"
```

#### Step 5: Update Main App

In `app/main.py`, add the new endpoint to the root response if needed.

### Adding New Features

To add new features to existing recommenders:

1. **Update Data Schema**: Add new columns to parquet files (in Go service export logic)
2. **Update Feature Extraction**: Modify `get_item_features_list()` or `get_user_features_list()` in recommender services
3. **Update Feature Engineering**: Add preprocessing in `app/utils/feature_engineering.py` if needed
4. **Update DataLoader**: Modify `_build_interactions_from_raw()`, `_build_menu_features_from_raw()`, or `_build_users_from_raw()` if schema changes
5. **Upload New Dataset**: Upload updated parquet files via `/api/v1/data/upload/batch`
6. **Retrain Models**: Train new models with updated features (auto_train will trigger if enabled)

## Best Practices

### 1. Model Training

- **Regular Retraining**: Retrain models periodically as new data arrives (recommended: weekly or when data changes significantly)
- **Hyperparameter Tuning**: Experiment with different loss functions (`warp`, `bpr`, `logistic`) and learning rates
- **Evaluation**: Always evaluate models before deploying (use `evaluate: true` in training request)
- **Version Control**: Keep track of model versions and their performance metrics
- **Dataset Consistency**: Always use complete dataset snapshots (all 5 files with same timestamp)

### 2. Data Management

- **Data Ingestion**: Upload parquet datasets via API endpoints (`/api/v1/data/upload` or `/upload/batch`)
- **Data Validation**: System validates dataset completeness (requires all 5 file types: orders, order_items, users, menus, stores)
- **Data Versioning**: Each dataset snapshot is timestamped and tracked via manifest (`datasets.json`)
- **Data Cleaning**: Handle missing values and outliers during feature engineering (done automatically in `DataLoader`)
- **Feature Engineering**: Create meaningful features that improve recommendations (see `app/utils/feature_engineering.py`)
- **Automatic Cleanup**: System keeps only the latest complete dataset to avoid storage bloat
- **File Naming**: Always use consistent naming pattern: `raw_<type>_<YYYYMMDD_HHMMSS>.parquet`

### 3. API Development

- **Error Handling**: Always handle errors gracefully (use HTTPException with appropriate status codes)
- **Input Validation**: Use Pydantic models for validation (see `app/models/recommendation.py`)
- **Logging**: Log important events and errors (use `logger` from `logging` module)
- **Documentation**: Keep API documentation up to date (Swagger UI auto-generates from docstrings)
- **Type Hints**: Use type hints for better code clarity and IDE support

### 4. Performance

- **Caching**: Cache loaded models in memory (models are loaded once and reused)
- **Async Operations**: Use async/await for I/O operations (API endpoints are async)
- **Batch Processing**: Process multiple recommendations in batches if needed
- **Model Optimization**: Use appropriate number of components and threads (default: 20 components, 4 threads)
- **Dataset Size**: Monitor dataset size; large datasets may require more memory

### 5. Security

- **Input Sanitization**: Validate and sanitize all inputs (Pydantic handles this)
- **Rate Limiting**: Implement rate limiting for production (not included by default)
- **Authentication**: Add authentication for production deployment (not included by default)
- **CORS**: Configure CORS properly for production (currently allows all origins; restrict in production)
- **Environment Variables**: Never commit `.env` file; use `.env.example` as template

### 6. Code Quality

- **Follow PEP 8**: Use Python style guide conventions
- **Type Hints**: Add type hints to function signatures
- **Docstrings**: Document functions and classes with docstrings
- **Error Messages**: Provide clear, actionable error messages
- **Testing**: Write tests for new features (see `tests/` directory)

## Testing

### Running Tests

```bash
# Run all tests
pytest

# Run with coverage
pytest --cov=app --cov-report=html

# Run specific test file
pytest tests/test_recommendations.py

# Run with verbose output
pytest -v

# Run tests in watch mode (requires pytest-watch)
ptw
```

### Writing Tests

Example test structure:

```python
# tests/test_recommendations.py
import pytest
from app.services.menu_recommender import MenuRecommender

def test_menu_recommender_initialization():
    recommender = MenuRecommender()
    assert recommender.model_name == "menu"
    assert not recommender.is_trained

def test_menu_recommender_training():
    recommender = MenuRecommender()
    recommender.train(epochs=5, dataset_timestamp="20260128_120000")
    assert recommender.is_trained
```

### Test Coverage

Aim for at least 70% test coverage. Focus on:

- API endpoints (request/response validation)
- Service layer logic (recommendation algorithms)
- Core utilities (data loading, feature engineering)
- Error handling paths

### Integration Testing

For integration tests, you may need to:

1. Set up test datasets in `data/ingested/test/`
2. Mock external dependencies
3. Use test database or fixtures

## Troubleshooting

### Common Issues

#### 1. Model Not Found Error

**Error**: `Model file not found`

**Solution**: Train the model first using `/train/menu` or `/train/restaurant` endpoint

#### 2. User Not in Mappings

**Error**: `user id X not in user id mappings`

**Solution**: This is handled automatically - the system falls back to cold-start recommendations

#### 3. Memory Issues

**Error**: Out of memory during training

**Solution**:

- Reduce `num_components`
- Reduce batch size
- Use fewer threads

#### 4. Low Recommendation Quality

**Solutions**:

- Increase training epochs
- Try different loss functions
- Add more features
- Increase training data
- Tune hyperparameters

#### 5. Import Errors

**Error**: `ModuleNotFoundError`

**Solution**:

- Ensure virtual environment is activated
- Run `pip install -r requirements.txt`
- Check Python version (3.10+)

### Docker Issues

#### 1. Docker Build Fails with LightFM Error

**Error**: `AttributeError: 'dict' object has no attribute '__LIGHTFM_SETUP__'`

**Solution**:

- The Dockerfile is already configured to handle this issue
- Ensure you're using the provided Dockerfile from `docker/dev/Dockerfile`
- Try rebuilding without cache: `docker-compose build --no-cache`
- The Dockerfile uses Python 3.10 and installs lightfm from git to avoid this issue

#### 2. Container Won't Start

**Error**: Container exits immediately

**Solution**:

```bash
# Check logs
docker-compose logs api

# Check if port is already in use
lsof -i :8000

# Try restarting
docker-compose restart
```

#### 3. Changes Not Reflecting (Hot Reload Not Working)

**Solution**:

- Ensure volumes are mounted correctly in `docker-compose.yml`
- Check that files are being saved
- Restart container: `docker-compose restart`
- Verify volume mounts: `docker-compose exec api ls -la /app/app`

#### 4. Permission Denied Errors

**Error**: Permission denied when accessing files

**Solution**:

```bash
# Fix file permissions
sudo chown -R $USER:$USER .

# Or check file permissions
ls -la data/ingested/
```

#### 5. Port Already in Use

**Error**: `Bind for 0.0.0.0:8000 failed: port is already allocated`

**Solution**:

```bash
# Find process using port 8000
lsof -i :8000

# Kill the process or change port in docker-compose.yml
# Change "8000:8000" to "8001:8000"
```

#### 6. Docker Container Can't Access Data Files

**Error**: File not found errors for dataset files

**Solution**:

- Ensure dataset files are uploaded via API (`/api/v1/data/upload`) - files are stored in `./data/ingested/`
- Check volume mounts in `docker-compose.yml` (should mount `./data:/app/data`)
- Verify ingested datasets exist: `ls -la data/ingested/`
- Check container can see files: `docker-compose exec api ls -la /app/data/ingested/`
- Verify manifest file: `cat data/ingested/datasets.json`

#### 7. Models Not Persisting

**Error**: Trained models disappear after container restart

**Solution**:

- Ensure `./models` directory is mounted as volume in `docker-compose.yml`
- Check volume configuration
- Verify models directory exists: `ls -la models/`
- Check models in container: `docker-compose exec api ls -la /app/models/`

#### 8. Docker Build Takes Too Long

**Solution**:

- Use build cache: `docker-compose build` (without --no-cache for subsequent builds)
- Build only when dependencies change
- Consider using pre-built base images

### Debugging

Enable debug logging:

```python
# In app/main.py
logging.basicConfig(level=logging.DEBUG)
```

Check logs for detailed error messages and stack traces.

**Docker Debugging:**

```bash
# View container logs
docker-compose logs -f api

# Access container shell
docker-compose exec api bash

# Check container status
docker-compose ps

# Inspect container
docker inspect ku-food-recommendation-api
```

## Integration with Go Service

This Python service is designed to work with a Go backend service. Here's how they integrate:

### Data Flow

1. **Go Service** exports data from database → Parquet files
2. **Go Service** uploads parquet files → Python API (`/api/v1/data/upload` or `/upload/batch`)
3. **Python Service** ingests data → Stores in `data/ingested/<timestamp>/`
4. **Python Service** trains models → Saves to `models/`
5. **Go Service** requests recommendations → Python API (`/recommendations/menu/{profile_id}`)

### API Contract

**Upload Endpoint** (called by Go):

```
POST /api/v1/data/upload/batch
Content-Type: multipart/form-data
Files: raw_orders_*.parquet, raw_order_items_*.parquet, raw_users_*.parquet, raw_menus_*.parquet, raw_stores_*.parquet
Query: auto_train=true (optional, default: true)
```

**Recommendation Endpoint** (called by Go):

```
GET /recommendations/menu/{profile_id}?age={age}&hour={hour}&gender={gender}&k={k}
Response: { "profile_id": "...", "recommendations": [...], "k": 5, "model_type": "menu" }
```

### Error Handling

- **503 Service Unavailable**: Model not trained → Go should handle gracefully
- **500 Internal Server Error**: System error → Go should log and retry
- **422 Unprocessable Entity**: Invalid parameters → Go should validate before calling

## Project Conventions

### Code Style

- Follow PEP 8 Python style guide
- Use type hints for all function signatures
- Write docstrings for all public functions/classes
- Use meaningful variable names

### Git Workflow

- Create feature branches: `feature/description` or `fix/description`
- Write clear commit messages
- Keep commits focused and atomic
- Test before pushing

### File Organization

- Keep related code together (services, routes, models)
- One class per file (except small utilities)
- Group imports: standard library → third-party → local

### Naming Conventions

- **Files**: `snake_case.py`
- **Classes**: `PascalCase`
- **Functions/Variables**: `snake_case`
- **Constants**: `UPPER_SNAKE_CASE`

## Common Issues and Solutions

### Issue: "No ingested parquet dataset" error

**Solution**: Upload dataset files first:

```bash
curl -X POST "http://localhost:8000/api/v1/data/upload/batch" \
  -F "file=@raw_orders_*.parquet" \
  -F "file=@raw_order_items_*.parquet" \
  -F "file=@raw_users_*.parquet" \
  -F "file=@raw_menus_*.parquet" \
  -F "file=@raw_stores_*.parquet"
```

### Issue: Model training fails

**Check**:

1. Dataset files are complete (all 5 files)
2. Files have correct naming pattern
3. Files have same timestamp
4. Check logs: `docker-compose logs api` or application logs

### Issue: Recommendations return empty list

**Possible causes**:

1. Model not trained → Train model first
2. User not in training data → System falls back to cold-start
3. All items filtered out → Check `candidate_menu_ids` or `exclude_ordered` parameters

### Issue: Docker build fails

**Solution**:

- Ensure Docker has enough memory (LightFM compilation needs resources)
- Try: `docker-compose build --no-cache`
- Check Docker logs for specific errors

## Performance Considerations

### Model Training

- Training time depends on dataset size and hyperparameters
- Typical training: 5-30 minutes for medium datasets
- Use `num_threads` to parallelize (default: 4)
- Monitor memory usage during training

### Recommendation Speed

- First request: ~100-500ms (model loading)
- Subsequent requests: ~10-50ms (model cached)
- Cold-start recommendations: ~20-100ms

### Scalability

- Current setup: Single instance
- For production: Consider horizontal scaling with load balancer
- Models are stateless (can be shared across instances)
- Use shared storage for models (`models/` directory)

## Deployment Checklist

Before deploying to production:

- [ ] Set `DEBUG=false` in `.env`
- [ ] Set `LOG_LEVEL=INFO` or `WARNING`
- [ ] Configure CORS origins (restrict to known domains)
- [ ] Set up authentication/API keys
- [ ] Configure rate limiting
- [ ] Set up monitoring/logging
- [ ] Use production Dockerfile (`docker/prod/Dockerfile`)
- [ ] Set appropriate number of workers
- [ ] Configure health checks
- [ ] Set up backup for models directory
- [ ] Document API endpoints for team

## License

MIT License

## Author

KU Food Recommendation Team

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Add tests for new features
5. Ensure all tests pass (`pytest`)
6. Update documentation if needed
7. Commit your changes (`git commit -m 'Add amazing feature'`)
8. Push to the branch (`git push origin feature/amazing-feature`)
9. Open a Pull Request

## Support

For issues and questions:

- Open an issue on the repository
- Check existing issues first
- Provide detailed error messages and logs
- Include steps to reproduce the issue
