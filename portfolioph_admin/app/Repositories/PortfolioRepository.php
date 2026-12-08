<?php

namespace App\Repositories;

use App\Models\Portfolio;

class PortfolioRepository
{
    public function getUserPortfolios(int $userId)
    {
        return Portfolio::where('user_id', $userId)->get();
    }

    public function findById(int $id, int $userId): ?Portfolio
    {
        return Portfolio::withTrashed()->where('user_id', $userId)->find($id);
    }
}
