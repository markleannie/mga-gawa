<?php

namespace App\Filament\Resources\VocabularyWordResource\Pages;

use App\Filament\Resources\VocabularyWordResource;
use Filament\Actions;
use Filament\Resources\Pages\ListRecords;

class ListVocabularyWords extends ListRecords
{
    protected static string $resource = VocabularyWordResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\CreateAction::make(),
        ];
    }
}
