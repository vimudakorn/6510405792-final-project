package service

import "context"

type TransactionService interface {
	Do(ctx context.Context, fn func(ctx context.Context) error) error
}
