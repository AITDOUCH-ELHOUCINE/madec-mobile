import { ROLE_LABELS, type AppRole } from "../../lib/roles";

const STYLES: Record<AppRole, string> = {
  admin: "bg-violet-100 text-violet-800 ring-violet-200",
  gestionnaire: "bg-sky-100 text-sky-800 ring-sky-200",
  acheteur: "bg-emerald-100 text-emerald-800 ring-emerald-200",
  service: "bg-slate-100 text-slate-600 ring-slate-200",
};

export function RoleBadge({ role, className = "" }: { role: AppRole; className?: string }) {
  return (
    <span
      className={`inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-semibold ring-1 ring-inset ${STYLES[role]} ${className}`}
    >
      {ROLE_LABELS[role]}
    </span>
  );
}
