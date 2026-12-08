<?php

namespace App\Filament\Resources\ChildProfileResource\Pages;

use App\Filament\Resources\ChildProfileResource;
use Filament\Actions;
use Filament\Resources\Pages\EditRecord;

class EditChildProfile extends EditRecord
{
    protected static string $resource = ChildProfileResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\DeleteAction::make(),
        ];
    }
}
