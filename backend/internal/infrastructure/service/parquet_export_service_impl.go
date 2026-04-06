package service

import (
	"context"
	"fmt"
	"os"

	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/model"
	domainservice "github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/domain/service"
	"github.com/xitongsys/parquet-go-source/local"
	"github.com/xitongsys/parquet-go/parquet"
	"github.com/xitongsys/parquet-go/writer"
)

type parquetExportServiceImpl struct{}

func NewParquetExportServiceImpl() domainservice.ParquetExportService {
	return &parquetExportServiceImpl{}
}

func writeParquet[T any](ctx context.Context, filenamePrefix string, rows []*T) ([]byte, error) {
	tmp, err := os.CreateTemp("", filenamePrefix+"-*.parquet")
	if err != nil {
		return nil, fmt.Errorf("create temp file: %w", err)
	}
	tmpPath := tmp.Name()
	_ = tmp.Close()
	defer os.Remove(tmpPath)

	fw, err := local.NewLocalFileWriter(tmpPath)
	if err != nil {
		return nil, fmt.Errorf("open parquet writer: %w", err)
	}
	defer fw.Close()

	pw, err := writer.NewParquetWriter(fw, new(T), 4)
	if err != nil {
		return nil, fmt.Errorf("new parquet writer: %w", err)
	}
	pw.CompressionType = parquet.CompressionCodec_SNAPPY

	for _, r := range rows {
		select {
		case <-ctx.Done():
			_ = pw.WriteStop()
			return nil, ctx.Err()
		default:
		}
		if err := pw.Write(r); err != nil {
			_ = pw.WriteStop()
			return nil, fmt.Errorf("write parquet row: %w", err)
		}
	}
	if err := pw.WriteStop(); err != nil {
		return nil, fmt.Errorf("stop parquet writer: %w", err)
	}

	b, err := os.ReadFile(tmpPath)
	if err != nil {
		return nil, fmt.Errorf("read parquet file: %w", err)
	}
	return b, nil
}

func (s *parquetExportServiceImpl) OrdersToParquet(rows []model.OrderExportRow) ([]byte, error) {
	out := make([]*model.OrderExportRow, 0, len(rows))
	for i := range rows {
		out = append(out, &rows[i])
	}
	return writeParquet(context.Background(), "raw_orders", out)
}

func (s *parquetExportServiceImpl) OrderItemsToParquet(rows []model.OrderItemExportRow) ([]byte, error) {
	out := make([]*model.OrderItemExportRow, 0, len(rows))
	for i := range rows {
		out = append(out, &rows[i])
	}
	return writeParquet(context.Background(), "raw_order_items", out)
}

func (s *parquetExportServiceImpl) UsersToParquet(rows []model.UserExportRow) ([]byte, error) {
	out := make([]*model.UserExportRow, 0, len(rows))
	for i := range rows {
		out = append(out, &rows[i])
	}
	return writeParquet(context.Background(), "raw_users", out)
}

func (s *parquetExportServiceImpl) MenusToParquet(rows []model.MenuExportRow) ([]byte, error) {
	out := make([]*model.MenuExportRow, 0, len(rows))
	for i := range rows {
		out = append(out, &rows[i])
	}
	return writeParquet(context.Background(), "raw_menus", out)
}

func (s *parquetExportServiceImpl) StoresToParquet(rows []model.StoreExportRow) ([]byte, error) {
	out := make([]*model.StoreExportRow, 0, len(rows))
	for i := range rows {
		out = append(out, &rows[i])
	}
	return writeParquet(context.Background(), "raw_stores", out)
}
