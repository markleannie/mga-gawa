<?php

namespace App\Filament\Resources\ReadingProgressResource\Pages;

use App\Filament\Resources\ReadingProgressResource;
use Filament\Actions;
use Filament\Resources\Pages\EditRecord;

class EditReadingProgress extends EditRecord
{
    protected static string $resource = ReadingProgressResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\DeleteAction::make(),
        ];
    }
}
