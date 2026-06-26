import { AlertCircle, RefreshCw } from "lucide-react";

interface ErrorStateProps {
  message?: string;
  onRetry?: () => void;
}

export function ErrorState({
  message = "Impossible de charger les données. Vérifiez votre connexion et réessayez.",
  onRetry,
}: ErrorStateProps) {
  return (
    <div className="empty-state border-red-100 bg-red-50/40">
      <div className="empty-state-icon !bg-red-100 !text-red-600">
        <AlertCircle size={28} strokeWidth={1.5} />
      </div>
      <p className="empty-state-title text-red-900">Erreur de chargement</p>
      <p className="empty-state-desc text-red-700/90">{message}</p>
      {onRetry && (
        <button type="button" onClick={onRetry} className="btn-secondary mt-4">
          <RefreshCw size={16} />
          Réessayer
        </button>
      )}
    </div>
  );
}
