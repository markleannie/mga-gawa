<?php

namespace App\Filament\Resources\ChildProfileResource\Pages;

use App\Filament\Resources\ChildProfileResource;
use Filament\Actions;
use Filament\Resources\Pages\ListRecords;

class ListChildProfiles extends ListRecords
{
    protected static string $resource = ChildProfileResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\CreateAction::make(),
        ];
    }
}
