import { Link, useLocation } from "react-router-dom";
import { LogOut, X } from "lucide-react";
import { Logo } from "../brand/Logo";
import { useAuth } from "../../store/auth";
import { useCart } from "../../store/cart";
import { ROLE_LABELS } from "../../lib/roles";
import { navSectionsForRole, SECTION_LABELS } from "../../lib/nav";
import { useRole } from "../../lib/roles";
import { useSidebar } from "./SidebarContext";
import { useUnreadCount } from "../../hooks/useUnreadCount";

function NavLinks({ onNavigate, unread }: { onNavigate?: () => void; unread: number }) {
  const { user } = useAuth();
  const { count } = useCart();
  const { pathname } = useLocation();
  const { isStaff, isAcheteur } = useRole();
  const groups = navSectionsForRole(user?.role);

  return (
    <>
      {groups.map(({ section, items }) => (
        <div key={section} className={section !== "main" ? "mt-[15px]" : ""}>
          {isStaff && SECTION_LABELS[section] && (
            <p className="font-nav mb-1 px-3 text-[10px] font-bold uppercase tracking-wider text-primary-300">
              {SECTION_LABELS[section]}
            </p>
          )}
          {items.map((item) => {
            const active = pathname.startsWith(item.to);
            const isCart = item.to === "/orders" && isAcheteur;
            const badge = item.to === "/notifications" ? unread : isCart ? count() : 0;
            return (
              <Link
                key={item.to}
                to={item.to}
                onClick={onNavigate}
                className={`font-nav flex items-center gap-3 rounded-madec px-3 py-2 text-sm transition-colors ${
                  active
                    ? "bg-primary-50/15 font-bold text-white"
                    : "font-normal text-white/75 hover:bg-white/10 hover:text-white"
                }`}
              >
                <span className={active ? "text-primary-400" : "text-white/60"}>{item.icon}</span>
                <span className="flex-1">{item.label}</span>
                {badge > 0 && (
                  <span className="rounded-full bg-red-500 px-1.5 py-0.5 text-xs font-medium text-white">
                    {badge}
                  </span>
                )}
              </Link>
            );
          })}
        </div>
      ))}
    </>
  );
}

export function Sidebar() {
  const { user, logout } = useAuth();
  const { pathname } = useLocation();
  const { mobileOpen, setMobileOpen } = useSidebar();
  const { data: unreadData } = useUnreadCount();
  const unread = unreadData?.unread_count ?? 0;

  const closeMobile = () => setMobileOpen(false);

  return (
    <>
      {mobileOpen && (
        <button
          type="button"
          className="fixed inset-0 z-40 bg-black/40 lg:hidden"
          aria-label="Fermer le menu"
          onClick={closeMobile}
        />
      )}

      <aside
        className={`fixed inset-y-0 left-0 z-50 flex h-screen w-60 flex-col bg-primary-600 text-white shadow-sidebar lg:static lg:z-auto lg:shrink-0 lg:translate-x-0 ${
          mobileOpen ? "translate-x-0" : "-translate-x-full"
        } transition-transform duration-200`}
      >
        <div className="flex items-center justify-between border-b border-white/10 px-4 py-5">
          <Link to="/dashboard" onClick={closeMobile} className="block py-1">
            <Logo size="lg" />
          </Link>
          <button
            type="button"
            onClick={closeMobile}
            className="rounded p-1 text-slate-400 hover:text-white lg:hidden"
            aria-label="Fermer le menu"
          >
            <X size={20} />
          </button>
        </div>

        <nav className="flex-1 space-y-0.5 overflow-y-auto px-2 py-3">
          <NavLinks onNavigate={closeMobile} unread={unread} />
        </nav>

        <div className="border-t border-white/10 p-3">
          <Link
            to="/profile"
            onClick={closeMobile}
            className={`mb-2 block rounded-lg px-3 py-2 ${
              pathname === "/profile" ? "bg-white/10" : "hover:bg-white/5"
            }`}
          >
            <p className="truncate text-sm font-medium">
              {user?.first_name ? `${user.first_name} ${user.last_name ?? ""}`.trim() : user?.email}
            </p>
            <p className="truncate text-xs text-slate-400">
              {user?.role ? ROLE_LABELS[user.role] : ""}
            </p>
          </Link>
          <button
            type="button"
            onClick={() => { logout(); closeMobile(); }}
            className="flex w-full items-center gap-2 rounded-lg px-3 py-2 text-sm text-slate-300 hover:bg-white/5 hover:text-white"
          >
            <LogOut size={16} />
            Déconnexion
          </button>
        </div>
      </aside>
    </>
  );
}
