import { useMemo } from 'react';
import { EmptyState, ErrorState, PageHeader } from '../components/ui';
import { useFetch } from '../hooks/useFetch';
import type { AuditRow } from '../types';
import { formatRelative } from '../utils/format';
import { extractItems } from '../utils/lists';

export function AuditLogsPage() {
  const { data, error, loading, reload } = useFetch<unknown>('/api/audit-logs');
  const rows = useMemo(() => extractItems<AuditRow>(data), [data]);

  if (loading) {
    return <div className="text-slate-400">Loading audit trail…</div>;
  }
  if (error) {
    return <ErrorState message={error} onRetry={reload} />;
  }

  return (
    <div>
      <PageHeader title="Audit logs" subtitle="Append-only. There is no API to edit or delete these records." />
      {rows.length === 0 ? (
        <EmptyState title="No audit events" body="Mutations such as login, deploy, and container restart will appear here." />
      ) : (
        <div className="overflow-x-auto rounded-lg border border-line">
          <table className="w-full text-left text-sm">
            <thead className="bg-white/5 text-slate-400">
              <tr>
                <th className="px-3 py-2">When</th>
                <th className="px-3 py-2">Actor</th>
                <th className="px-3 py-2">Action</th>
                <th className="px-3 py-2">Resource</th>
              </tr>
            </thead>
            <tbody>
              {rows.map((row) => (
                <tr key={row.id} className="border-t border-line">
                  <td className="px-3 py-2">{formatRelative(row.created_at)}</td>
                  <td className="px-3 py-2">{row.user?.name ?? 'system'}</td>
                  <td className="px-3 py-2 font-mono text-xs">{row.action}</td>
                  <td className="px-3 py-2">
                    {row.resource_type ?? '—'} {row.resource_id ?? ''}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
