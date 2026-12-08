<?php

namespace App\Services;

// Portfolio writes and delta reads share SyncService's transactional contract.
class PortfolioService extends SyncService {}
