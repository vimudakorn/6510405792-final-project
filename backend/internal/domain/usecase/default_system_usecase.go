package usecase

import "context"

type DefaultSystemUsecase interface {
	SetDefaultSystem(ctx context.Context) error
}
