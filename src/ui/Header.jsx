import { Link } from "react-router-dom";
import { Logout } from "../features/authentication/Logout";
import UserAvatar from "../features/authentication/UserAvatar";

export default function Header() {
    return (
        <header className="flex items-center justify-between gap-4 border-b border-stone-200 bg-white px-6 py-3">
            <span className="inline-flex items-center gap-2 rounded-full border border-amber-300 bg-amber-50 px-3 py-1 text-xs font-semibold text-amber-800">
                <span
                    className="h-2 w-2 rounded-full bg-amber-500"
                    aria-hidden="true"
                />
                Demo environment - sample data
            </span>
            <div className="flex items-center gap-4">
                <UserAvatar />
                <Link
                    to="/account"
                    className="rounded-md px-3 py-1.5 text-sm font-medium text-stone-600 hover:bg-stone-100"
                >
                    Account
                </Link>
                <Logout />
            </div>
        </header>
    );
}
