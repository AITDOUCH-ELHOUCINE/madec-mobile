import { Bell, Menu } from "lucide-react";
import { Link } from "react-router-dom";
import { useAuth } from "../../store/auth";
import { ROLE_LABELS } from "../../lib/roles";
import { useSidebar } from "./SidebarContext";
import { useUnreadCount } from "../../hooks/useUnreadCount";

export function TopBar() {
  const { user } = useAuth();
  const { toggleMobile } = useSidebar();
  const { data } = useUnreadCount();
  const unread = data?.unread_count ?? 0;
  const displayName = user?.first_name
    ? `${user.first_name} ${user.last_name ?? ""}`.trim()
    : user?.email;

  return (
    <header className="sticky top-0 z-30 flex h-12 shrink-0 items-center justify-between border-b border-madec-border bg-madec-surface px-4 sm:px-6">
      <button
        type="button"
        onClick={toggleMobile}
        className="rounded-madec p-2 text-madec-secondary hover:bg-madec-bg lg:hidden"
        aria-label="Ouvrir le menu"
      >
        <Menu size={20} />
      </button>

      <p className="truncate text-sm font-semibold text-madec-text lg:hidden">{displayName}</p>

      <div className="ml-auto flex items-center gap-3">
        <Link
          to="/notifications"
          className="relative rounded-madec p-2 text-madec-muted hover:bg-madec-bg hover:text-primary-600"
          title="Notifications"
        >
          <Bell size={18} />
          {unread > 0 && (
            <span className="absolute right-0.5 top-0.5 flex h-4 min-w-4 items-center justify-center rounded-full bg-madec-danger px-1 text-[10px] font-bold text-white">
              {unread > 9 ? "9+" : unread}
            </span>
          )}
        </Link>

        <div className="hidden text-right sm:block">
          <p className="text-sm font-medium text-slate-900">{displayName}</p>
          <p className="text-xs text-slate-500">{user?.role ? ROLE_LABELS[user.role] : ""}</p>
        </div>
      </div>
    </header>
  );
}
