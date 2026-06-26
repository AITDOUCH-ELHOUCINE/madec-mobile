import { orderStatusLabel } from "../../lib/labels";

const STATUS_COLORS: Record<string, string> = {
  pending:    "bg-amber-100 text-amber-800 ring-1 ring-amber-200/60",
  validated:  "bg-primary-100 text-primary-800 ring-1 ring-primary-200/60",
  processing: "bg-indigo-100 text-indigo-800 ring-1 ring-indigo-200/60",
  ready:      "bg-violet-100 text-violet-800 ring-1 ring-violet-200/60",
  delivered:  "bg-emerald-100 text-emerald-800 ring-1 ring-emerald-200/60",
  cancelled:  "bg-red-100 text-red-800 ring-1 ring-red-200/60",
  active:     "bg-emerald-100 text-emerald-800 ring-1 ring-emerald-200/60",
  inactive:   "bg-slate-100 text-slate-600 ring-1 ring-slate-200/60",
};

const EXTRA_LABELS: Record<string, string> = {
  active: "Actif",
  inactive: "Inactif",
};

export function StatusBadge({ status }: { status: string }) {
  const color = STATUS_COLORS[status] ?? "bg-slate-100 text-slate-600 ring-1 ring-slate-200/60";
  const label = EXTRA_LABELS[status] ?? orderStatusLabel(status);
  return <span className={`badge ${color}`}>{label}</span>;
}
