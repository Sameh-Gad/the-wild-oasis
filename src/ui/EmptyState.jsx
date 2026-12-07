import { useLocation, useNavigate } from "react-router-dom";
import Button from "./Button";

export default function EmptyState({
    title = "Nothing to show",
    message = "No records match the current filters.",
    actionLabel = "Reset filters",
    onReset,
    className = "",
}) {
    const navigate = useNavigate();
    const location = useLocation();

    function handleReset() {
        if (onReset) {
            onReset();
            return;
        }

        navigate(location.pathname, { replace: true });
    }

    return (
        <div
            role="status"
            className={`rounded-xl border border-dashed border-stone-300 bg-white p-8 text-center shadow-sm ${className}`}
        >
            <p className="text-base font-semibold text-stone-800">{title}</p>
            <p className="mx-auto mt-2 max-w-md text-sm leading-6 text-stone-500">
                {message}
            </p>
            <div className="mt-5 flex justify-center">
                <Button
                    variation="secondary"
                    size="small"
                    onClick={handleReset}
                >
                    {actionLabel}
                </Button>
            </div>
        </div>
    );
}
