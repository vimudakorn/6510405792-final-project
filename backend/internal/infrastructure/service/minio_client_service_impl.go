package service

import (
	"bytes"
	"context"
	"io"
	"log/slog"

	"github.com/minio/minio-go/v7"
	"github.com/minio/minio-go/v7/pkg/credentials"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/config"
)

type minioClientServiceImpl struct {
	minioClient *minio.Client
	bucket      string
}

// NewMinioClientServiceImpl creates a new MinIO client service implementation.
// It initializes the MinIO client connection and ensures the required bucket exists.
func NewMinioClientServiceImpl(cfg *config.MinIOConfig) (service.MinIOClientService, error) {
	minioClient, err := minio.New(cfg.Endpoint, &minio.Options{
		Creds:  credentials.NewStaticV4(cfg.AccessKey, cfg.SecretKey, ""),
		Secure: cfg.UseSSL,
	})
	if err != nil {
		return nil, err
	}

	service := &minioClientServiceImpl{
		minioClient: minioClient,
		bucket:      cfg.Bucket,
	}

	// Automatically create bucket if it doesn't exist
	if err := service.ensureBucketExists(context.Background()); err != nil {
		slog.Error("Failed to ensure bucket exists", "bucket", cfg.Bucket, "error", err)
		return nil, err
	}

	return service, nil
}

// UploadFile uploads a file to MinIO storage and returns the full URL of the uploaded file.
func (s *minioClientServiceImpl) UploadFile(ctx context.Context, key string, data []byte, contentType string) (string, error) {
	_, err := s.minioClient.PutObject(ctx, s.bucket, key, bytes.NewReader(data), int64(len(data)), minio.PutObjectOptions{
		ContentType: contentType,
	})
	if err != nil {
		return "", err
	}
	return s.minioClient.EndpointURL().String() + "/" + s.bucket + "/" + key, nil
}

// DeleteFile removes a file from MinIO storage using the provided object key.
func (s *minioClientServiceImpl) DeleteFile(ctx context.Context, key string) error {
	if err := s.minioClient.RemoveObject(ctx, s.bucket, key, minio.RemoveObjectOptions{}); err != nil {
		return err
	}
	return nil
}

// GetFile retrieves a file from MinIO storage and returns its content as a byte array.
func (s *minioClientServiceImpl) GetFile(ctx context.Context, key string) ([]byte, error) {
	object, err := s.minioClient.GetObject(ctx, s.bucket, key, minio.GetObjectOptions{})
	if err != nil {
		return nil, err
	}
	return io.ReadAll(object)
}

// ensureBucketExists checks if the bucket exists and creates it if it doesn't.
// This function is called during service initialization to ensure the required bucket is available.
func (s *minioClientServiceImpl) ensureBucketExists(ctx context.Context) error {
	// Check if the bucket already exists
	exists, err := s.minioClient.BucketExists(ctx, s.bucket)
	if err != nil {
		slog.Error("Failed to check bucket existence", "bucket", s.bucket, "error", err)
		return err
	}

	// Create the bucket if it doesn't exist
	if !exists {
		slog.Info("Bucket does not exist, creating new bucket", "bucket", s.bucket)

		err = s.minioClient.MakeBucket(ctx, s.bucket, minio.MakeBucketOptions{})
		if err != nil {
			slog.Error("Failed to create bucket", "bucket", s.bucket, "error", err)
			return err
		}

		slog.Info("Bucket created successfully", "bucket", s.bucket)
	} else {
		slog.Info("Bucket already exists", "bucket", s.bucket)
	}

	return nil
}
