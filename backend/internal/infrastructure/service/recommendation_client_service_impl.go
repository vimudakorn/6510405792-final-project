package service

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"mime/multipart"
	"net/http"
	"net/url"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/config"
)

const (
	pathUpload        = "/api/v1/data/upload"
	pathUploadBatch   = "/api/v1/data/upload/batch"
	pathMenuRec       = "/recommendations/menu"
	pathRestaurantRec = "/recommendations/restaurant"
)

type recommendationResponse struct {
	Recommendations []int64 `json:"recommendations"`
}

type recommendationClientServiceImpl struct {
	baseURL    string
	authHeader string
	authValue  string
	formField  string
	client     *http.Client
}

func NewRecommendationServiceHTTPClient(cfg *config.RecommendationServiceConfig) service.RecommendationClientService {
	timeout := cfg.Timeout
	if timeout <= 0 {
		timeout = 60 * time.Second
	}

	return &recommendationClientServiceImpl{
		baseURL:    strings.TrimSuffix(cfg.URL, "/"),
		authHeader: cfg.AuthHeader,
		authValue:  cfg.AuthValue,
		formField:  cfg.FormField,
		client:     &http.Client{Timeout: timeout},
	}
}

func (s *recommendationClientServiceImpl) urlFor(path string) string {
	return s.baseURL + path
}

func (s *recommendationClientServiceImpl) UploadDataset(ctx context.Context, filename string, data []byte, contentType string) error {
	if s.baseURL == "" {
		return fmt.Errorf("RECOMMENDATION_SERVICE_URL is required")
	}
	if s.formField == "" {
		s.formField = "file"
	}

	var body bytes.Buffer
	writer := multipart.NewWriter(&body)

	part, err := writer.CreateFormFile(s.formField, filepath.Base(filename))
	if err != nil {
		return fmt.Errorf("create multipart file: %w", err)
	}
	if _, err := part.Write(data); err != nil {
		return fmt.Errorf("write multipart file: %w", err)
	}

	if err := writer.Close(); err != nil {
		return fmt.Errorf("close multipart writer: %w", err)
	}

	req, err := http.NewRequestWithContext(ctx, http.MethodPost, s.urlFor(pathUpload), &body)
	if err != nil {
		return fmt.Errorf("create request: %w", err)
	}
	req.Header.Set("Content-Type", writer.FormDataContentType())
	if contentType != "" {
		req.Header.Set("X-File-Content-Type", contentType)
	}
	if s.authHeader != "" && s.authValue != "" {
		req.Header.Set(s.authHeader, s.authValue)
	}

	resp, err := s.client.Do(req)
	if err != nil {
		return fmt.Errorf("upload request failed: %w", err)
	}
	defer resp.Body.Close()

	if resp.StatusCode < 200 || resp.StatusCode >= 300 {
		b, _ := io.ReadAll(io.LimitReader(resp.Body, 8*1024))
		return fmt.Errorf("upload failed: status=%d body=%q", resp.StatusCode, string(b))
	}

	return nil
}

func (s *recommendationClientServiceImpl) UploadDatasetBatch(ctx context.Context, files []service.DatasetUploadFile, autoTrain bool) error {
	if s.baseURL == "" {
		return fmt.Errorf("RECOMMENDATION_SERVICE_URL is required")
	}
	if s.formField == "" {
		s.formField = "file"
	}
	if len(files) == 0 {
		return fmt.Errorf("no files to upload")
	}

	uploadURL, err := url.Parse(s.urlFor(pathUploadBatch))
	if err != nil {
		return fmt.Errorf("parse upload url: %w", err)
	}
	q := uploadURL.Query()
	q.Set("auto_train", fmt.Sprintf("%t", autoTrain))
	uploadURL.RawQuery = q.Encode()

	var body bytes.Buffer
	writer := multipart.NewWriter(&body)

	for _, f := range files {
		part, err := writer.CreateFormFile(s.formField, filepath.Base(f.Filename))
		if err != nil {
			return fmt.Errorf("create multipart file: %w", err)
		}
		if _, err := part.Write(f.Data); err != nil {
			return fmt.Errorf("write multipart file: %w", err)
		}
	}

	if err := writer.Close(); err != nil {
		return fmt.Errorf("close multipart writer: %w", err)
	}

	req, err := http.NewRequestWithContext(ctx, http.MethodPost, uploadURL.String(), &body)
	if err != nil {
		return fmt.Errorf("create request: %w", err)
	}
	req.Header.Set("Content-Type", writer.FormDataContentType())
	if s.authHeader != "" && s.authValue != "" {
		req.Header.Set(s.authHeader, s.authValue)
	}

	resp, err := s.client.Do(req)
	if err != nil {
		return fmt.Errorf("upload request failed: %w", err)
	}
	defer resp.Body.Close()

	if resp.StatusCode < 200 || resp.StatusCode >= 300 {
		b, _ := io.ReadAll(io.LimitReader(resp.Body, 8*1024))
		return fmt.Errorf("upload failed: status=%d body=%q", resp.StatusCode, string(b))
	}

	return nil
}

func (s *recommendationClientServiceImpl) GetMenuRecommendations(ctx context.Context, profileID string, k int, candidateMenuIDs []int64, age, hour *int, gender string) ([]int64, error) {
	return s.getRecommendations(ctx, pathMenuRec, profileID, k, "candidate_menu_ids", candidateMenuIDs, age, hour, gender)
}

func (s *recommendationClientServiceImpl) GetRestaurantRecommendations(ctx context.Context, profileID string, k int, candidateStoreIDs []int64, age, hour *int, gender string) ([]int64, error) {
	return s.getRecommendations(ctx, pathRestaurantRec, profileID, k, "candidate_store_ids", candidateStoreIDs, age, hour, gender)
}

func (s *recommendationClientServiceImpl) getRecommendations(
	ctx context.Context,
	pathPrefix string,
	profileID string,
	k int,
	candidateParam string,
	candidateIDs []int64,
	age, hour *int,
	gender string,
) ([]int64, error) {
	if s.baseURL == "" {
		return nil, fmt.Errorf("RECOMMENDATION_SERVICE_URL is required")
	}
	path := pathPrefix + "/" + url.PathEscape(profileID)
	u, err := url.Parse(s.urlFor(path))
	if err != nil {
		return nil, fmt.Errorf("parse url: %w", err)
	}
	q := u.Query()
	q.Set("k", strconv.Itoa(k))
	if len(candidateIDs) > 0 {
		parts := make([]string, len(candidateIDs))
		for i, id := range candidateIDs {
			parts[i] = strconv.FormatInt(id, 10)
		}
		q.Set(candidateParam, strings.Join(parts, ","))
	}
	// Age, hour, and gender are REQUIRED - must be provided
	if age == nil {
		return nil, fmt.Errorf("age is required for recommendations")
	}
	if hour == nil {
		return nil, fmt.Errorf("hour is required for recommendations")
	}
	if gender == "" {
		return nil, fmt.Errorf("gender is required for recommendations")
	}
	q.Set("age", strconv.Itoa(*age))
	q.Set("hour", strconv.Itoa(*hour))
	q.Set("gender", gender)
	u.RawQuery = q.Encode()

	req, err := http.NewRequestWithContext(ctx, http.MethodGet, u.String(), nil)
	if err != nil {
		return nil, fmt.Errorf("create request: %w", err)
	}
	if s.authHeader != "" && s.authValue != "" {
		req.Header.Set(s.authHeader, s.authValue)
	}

	resp, err := s.client.Do(req)
	if err != nil {
		return nil, fmt.Errorf("recommendation request failed: %w", err)
	}
	defer resp.Body.Close()

	if resp.StatusCode < 200 || resp.StatusCode >= 300 {
		b, _ := io.ReadAll(io.LimitReader(resp.Body, 8*1024))
		return nil, fmt.Errorf("recommendation failed: status=%d body=%q", resp.StatusCode, string(b))
	}

	var out recommendationResponse
	if err := json.NewDecoder(resp.Body).Decode(&out); err != nil {
		return nil, fmt.Errorf("decode recommendation response: %w", err)
	}
	return out.Recommendations, nil
}
