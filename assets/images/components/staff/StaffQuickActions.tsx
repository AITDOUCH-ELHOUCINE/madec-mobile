import type { ReactNode } from "react";
import { Link } from "react-router-dom";
import {
  Clock,
  Package,
  Layers,
  Users,
  RefreshCw,
  Image,
  BookUser,
  Smartphone,
  ShoppingCart,
} from "lucide-react";
import type { DashboardData } from "../../lib/types";

interface ActionCard {
  to: string;
  label: string;
  description: string;
  icon: ReactNode;
  highlight?: boolean;
}

function ActionGrid({ items }: { items: ActionCard[] }) {
  return (
    <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
      {items.map((item) => (
        <Link
          key={item.to}
          to={item.to}
          className={`dashboard-stat group flex items-start gap-3 ${
            item.highlight ? "ring-1 ring-amber-200 bg-amber-50/50" : ""
          }`}
        >
          <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-madec bg-primary-100 text-primary-600 group-hover:bg-primary-200/60">
            {item.icon}
          </div>
          <div>
            <p className="text-sm font-semibold text-madec-heading">{item.label}</p>
            <p className="text-xs font-medium text-madec-muted">{item.description}</p>
          </div>
        </Link>
      ))}
    </div>
  );
}

export function StaffQuickActions({
  isAdmin,
  stats,
}: {
  isAdmin: boolean;
  stats?: DashboardData["admin_stats"];
}) {
  const pending = stats?.pending_orders ?? 0;
  const uncategorized = stats?.uncategorized_mobile_products ?? 0;

  const shared: ActionCard[] = [
    {
      to: "/orders?status=pending",
      label: "Commandes en attente",
      description: pending > 0 ? `${pending} à valider` : "Aucune en attente",
      icon: <Clock size={18} />,
      highlight: pending > 0,
    },
    {
      to: "/products",
      label: "Catalogue produits",
      description: "Créer, modifier, assigner",
      icon: <Package size={18} />,
    },
    {
      to: "/catalog",
      label: "Référentiels",
      description: "Sync ERP + catégories mobile",
      icon: <Layers size={18} />,
    },
  ];

  if (uncategorized > 0) {
    shared.push({
      to: "/products?missing_mobile_category=true",
      label: "Sans catégorie mobile",
      description: `${uncategorized} produit(s) à classer`,
      icon: <Smartphone size={18} />,
      highlight: true,
    });
  }

  const gestOnly: ActionCard[] = [
    ...shared,
    {
      to: "/users",
      label: "Utilisateurs",
      description: "Consultation en lecture seule",
      icon: <Users size={18} />,
    },
    {
      to: "/orders",
      label: "Toutes les commandes",
      description: "Filtres et changements de statut",
      icon: <ShoppingCart size={18} />,
    },
  ];

  const adminOnly: ActionCard[] = [
    ...shared,
    {
      to: "/users",
      label: "Utilisateurs",
      description: "Création, rôles, plafonds",
      icon: <Users size={18} />,
    },
    {
      to: "/sync",
      label: "Sync ETL",
      description: "Serveur intermédiaire",
      icon: <RefreshCw size={18} />,
    },
    {
      to: "/banners",
      label: "Bannières",
      description: "Accueil application mobile",
      icon: <Image size={18} />,
    },
    {
      to: "/annuaire",
      label: "Annuaire",
      description: "Contacts MADEC",
      icon: <BookUser size={18} />,
    },
  ];

  return (
    <div className="space-y-3">
      <h2 className="text-sm font-semibold uppercase tracking-wide text-slate-500">
        {isAdmin ? "Administration" : "Actions rapides"}
      </h2>
      <ActionGrid items={isAdmin ? adminOnly : gestOnly} />
    </div>
  );
}
