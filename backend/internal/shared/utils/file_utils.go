package utils

import (
	"errors"
	"fmt"
	"io"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/gofiber/fiber/v2"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/constants"
)

// ParseFormFile parses and validates a form file from the request
// Returns FormFileData with file name, file data, and content type
// Returns error if file is missing or cannot be read
func ParseFormFile(c *fiber.Ctx, formFieldName string) (*model.FormFileData, error) {
	// Validate file upload
	fileHeader, err := c.FormFile(formFieldName)
	if err != nil {
		return nil, fmt.Errorf("%s is required", formFieldName)
	}
	if fileHeader == nil {
		return nil, fmt.Errorf("%s is required", formFieldName)
	}

	// Read file data
	file, err := fileHeader.Open()
	if err != nil {
		return nil, errors.New("failed to read file")
	}
	defer file.Close()

	fileData, err := io.ReadAll(file)
	if err != nil {
		return nil, errors.New("failed to read file data")
	}
	// Validate file is not empty
	if len(fileData) == 0 {
		return nil, errors.New("file cannot be empty")
	}

	// Get content type
	contentType := fileHeader.Header.Get("Content-Type")
	if contentType == "" {
		contentType = "application/octet-stream" // default content type
	}

	return &model.FormFileData{
		FileName:    fileHeader.Filename,
		FileData:    fileData,
		ContentType: contentType,
	}, nil
}

// GetFileNameFromForm gets file name from form value or falls back to uploaded file name
func GetFileNameFromForm(c *fiber.Ctx, formFieldName string, fallbackFileName string) string {
	fileName := c.FormValue(formFieldName)
	if fileName == "" {
		fileName = fallbackFileName
	}
	return fileName
}

// ParseFormFiles parses and validates multiple form files from the request
// Returns array of FormFileData with file name, file data, and content type
// Returns error if no files are found or cannot be read
func ParseFormFiles(c *fiber.Ctx, formFieldName string) ([]*model.FormFileData, error) {
	// Parse multipart form
	form, err := c.MultipartForm()
	if err != nil {
		return nil, errors.New("failed to parse multipart form")
	}

	// Get files from the specified field name
	files := form.File[formFieldName]
	if len(files) == 0 {
		return nil, errors.New("files are required")
	}

	var fileDataList []*model.FormFileData

	// Process each file
	for _, fileHeader := range files {
		if fileHeader == nil {
			continue
		}

		// Read file data
		file, err := fileHeader.Open()
		if err != nil {
			return nil, errors.New("failed to read file")
		}

		data, err := io.ReadAll(file)
		file.Close()
		if err != nil {
			return nil, errors.New("failed to read file data")
		}

		// Validate file is not empty
		if len(data) == 0 {
			return nil, errors.New("file cannot be empty")
		}

		// Get content type
		contentType := fileHeader.Header.Get("Content-Type")
		if contentType == "" {
			contentType = "application/octet-stream" // default content type
		}

		fileDataList = append(fileDataList, &model.FormFileData{
			FileName:    fileHeader.Filename,
			FileData:    data,
			ContentType: contentType,
		})
	}

	if len(fileDataList) == 0 {
		return nil, errors.New("no valid files found")
	}

	return fileDataList, nil
}

// generateObjectKey creates a unique object key for MinIO storage
func GenerateObjectKey(path, profileID, fileName string) string {
	// Create a unique key: {path}/{profileID}/{timestamp}_{filename}
	timestamp := time.Now().Unix()
	ext := filepath.Ext(fileName)
	baseName := strings.TrimSuffix(fileName, ext)
	return fmt.Sprintf("%s/%s/%d_%s%s", path, profileID, timestamp, baseName, ext)
}

// GenerateRiderDocumentObjectKey creates a unique object key for rider documents in MinIO.
// Format: rider-documents/{riderID}/{documentType}/{timestamp}_{filename}
func GenerateRiderDocumentObjectKey(riderID int64, documentType, fileName string) string {
	timestamp := time.Now().Unix()
	ext := filepath.Ext(fileName)
	baseName := strings.TrimSuffix(fileName, ext)
	return fmt.Sprintf("%s/%s/%s/%d_%s%s", constants.RiderDocumentsPath, strconv.FormatInt(riderID, 10), documentType, timestamp, baseName, ext)
}

// ParseFormFileOptional parses and validates a form file from the request (optional)
// Returns FormFileData with file name, file data, and content type if file exists
// Returns nil, nil if file is not provided
func ParseFormFileOptional(c *fiber.Ctx, formFieldName string) (*model.FormFileData, error) {
	// Try to get file, but don't error if it doesn't exist
	fileHeader, err := c.FormFile(formFieldName)
	if err != nil {
		// File is optional, return nil if not provided
		return nil, nil
	}
	if fileHeader == nil {
		return nil, nil
	}

	// Read file data
	file, err := fileHeader.Open()
	if err != nil {
		return nil, errors.New("failed to read file")
	}
	defer file.Close()

	fileData, err := io.ReadAll(file)
	if err != nil {
		return nil, errors.New("failed to read file data")
	}
	// Validate file is not empty
	if len(fileData) == 0 {
		return nil, errors.New("file cannot be empty")
	}

	// Get content type
	contentType := fileHeader.Header.Get("Content-Type")
	if contentType == "" {
		contentType = "application/octet-stream" // default content type
	}

	return &model.FormFileData{
		FileName:    fileHeader.Filename,
		FileData:    fileData,
		ContentType: contentType,
	}, nil
}
