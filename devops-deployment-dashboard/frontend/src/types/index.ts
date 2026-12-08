export type Role = 'admin' | 'developer' | 'viewer';

export interface User {
  two_factor_enabled?: boolean;
  two_factor_required?: boolean;
  id: number;
  name: string;
  email: string;
  role: Role;
}

export interface ApiEnvelope<T> {
  success: boolean;
  message: string;
  data: T;
  code?: string;
}

export interface Paginated<T> {
  data: T[];
  meta?: { current_page: number; last_page: number; total: number };
}

export interface Application {
  id: number;
  name: string;
  slug: string;
  description?: string | null;
  environment: string;
  current_version: string | null;
  status: string;
  repository_url: string | null;
  repository_owner?: string | null;
  repository_name?: string | null;
  branch: string;
  is_demo: boolean;
  docker_image?: string | null;
  docker_container: string | null;
  docker_compose_file?: string | null;
  health_check_url?: string | null;
  deployment_path?: string | null;
  port?: number | null;
  server?: { id: number; name: string; is_demo: boolean } | null;
  latest_health?: { status: string; http_status: number | null; latency_ms: number | null; checked_at: string | null } | null;
  latest_deployment?: { status: string; created_at: string } | null;
  github?: { has_token: boolean; has_webhook_secret: boolean } | null;
}

export interface Deployment {
  id: number;
  application?: { id: number; name: string; is_demo: boolean };
  version: string | null;
  branch: string;
  status: string;
  duration: number | null;
  triggered_by: string | null;
  trigger_source?: string | null;
  created_at: string;
  error_message: string | null;
  commit_sha: string | null;
}

export interface DeploymentLog {
  id: number;
  level: string;
  message: string;
  logged_at: string;
}

export interface Server {
  id: number;
  name: string;
  host: string;
  ssh_port: number;
  ssh_user: string;
  driver: string;
  is_demo: boolean;
  status: string;
  metrics: {
    available: boolean;
    cpu_percent: number | null;
    memory_percent: number | null;
    disk_percent: number | null;
    load: string | null;
    uptime_seconds: number | null;
    reason?: string;
  };
}

export interface Container {
  id: number;
  name: string;
  image: string | null;
  status: string;
  health: string;
  cpu_percent: number | null;
  memory_usage_bytes: number | null;
  observed_at: string | null;
}

export interface AuditRow {
  id: number;
  action: string;
  resource_type: string | null;
  resource_id: number | null;
  created_at: string;
  user?: { name: string } | null;
}
