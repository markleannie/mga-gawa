export function PageHeader({ title, subtitle, actions }: { title: string; subtitle?: string; actions?: React.ReactNode }) {
  return (
    <div className="mb-6 flex flex-wrap items-start justify-between gap-4">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">{title}</h1>
        {subtitle ? <p className="mt-1 text-sm text-slate-400">{subtitle}</p> : null}
      </div>
      {actions}
    </div>
  );
}

export function MetricCard({
  label,
  value,
  hint,
}: {
  label: string;
  value: React.ReactNode;
  hint?: string;
}) {
  return (
    <div className="rounded-lg border border-line bg-panel p-4">
      <div className="text-xs uppercase tracking-wide text-slate-400">{label}</div>
      <div className="mt-2 font-mono text-2xl text-slate-50">{value}</div>
      {hint ? <div className="mt-1 text-xs text-slate-500">{hint}</div> : null}
    </div>
  );
}

export function EmptyState({ title, body }: { title: string; body: string }) {
  return (
    <div className="rounded-lg border border-dashed border-line p-8 text-center">
      <div className="text-sm font-medium">{title}</div>
      <p className="mt-1 text-sm text-slate-400">{body}</p>
    </div>
  );
}

export function ErrorState({ message, onRetry }: { message: string; onRetry?: () => void }) {
  return (
    <div className="rounded-lg border border-rose-500/30 bg-rose-500/10 p-4 text-sm text-rose-200">
      <div>{message}</div>
      {onRetry ? (
        <button type="button" className="mt-2 text-sky-300" onClick={onRetry}>
          Retry
        </button>
      ) : null}
    </div>
  );
}

export function StatusBadge({ status }: { status: string | null | undefined }) {
  const value = (status ?? 'unknown').toLowerCase();
  const color =
    value.includes('success') || value === 'healthy' || value === 'online' || value === 'running'
      ? 'bg-emerald-500'
      : value.includes('fail') || value === 'unhealthy' || value === 'offline' || value === 'stopped'
        ? 'bg-rose-500'
        : value.includes('run') || value === 'queued' || value === 'pending'
          ? 'bg-amber-400'
          : 'bg-slate-500';
  return (
    <span className="inline-flex items-center gap-2 text-sm">
      <span className={`h-2 w-2 rounded-full ${color}`} />
      <span className="capitalize">{status ?? 'unknown'}</span>
    </span>
  );
}

export function DemoTag({ show }: { show: boolean }) {
  if (!show) {
    return null;
  }
  return <span className="ml-2 rounded bg-amber-500/20 px-1.5 py-0.5 text-[10px] uppercase tracking-wide text-amber-200">Demo</span>;
}

export function ConfirmDialog({
  open,
  title,
  body,
  confirmLabel,
  onCancel,
  onConfirm,
}: {
  open: boolean;
  title: string;
  body: string;
  confirmLabel: string;
  onCancel: () => void;
  onConfirm: () => void;
}) {
  if (!open) {
    return null;
  }
  return (
    <div className="fixed inset-0 z-50 grid place-items-center bg-black/60 p-4">
      <div className="w-full max-w-md rounded-lg border border-line bg-panel p-5">
        <h2 className="text-lg font-semibold">{title}</h2>
        <p className="mt-2 text-sm text-slate-300">{body}</p>
        <div className="mt-5 flex justify-end gap-2">
          <button type="button" className="rounded-md px-3 py-2 text-sm text-slate-300 hover:bg-white/5" onClick={onCancel}>
            Cancel
          </button>
          <button type="button" className="rounded-md bg-sky-500 px-3 py-2 text-sm text-ink hover:bg-sky-400" onClick={onConfirm}>
            {confirmLabel}
          </button>
        </div>
      </div>
    </div>
  );
}

export function metricOrUnavailable(value: number | string | null | undefined, suffix = '') {
  if (value === null || value === undefined || value === '') {
    return 'Unavailable';
  }
  return `${value}${suffix}`;
}
